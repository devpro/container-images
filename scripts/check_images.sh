#!/usr/bin/env bash
# checks the images of this repository as the CI does, before a commit: definition scan, clean build, image scan, then a run of each image
# leaves out the security workshop images, which are vulnerable on purpose
#
# Usage: scripts/check_images.sh [image]...
# Checks every image when none is named.
# Needs Docker and a local Trivy binary, because no scanner runs from an image on the workstation.

set -euo pipefail

cd "$(dirname "$0")/.."

all_images=(alpine-node ubuntu-node ubuntu-node-playwright ubuntu-dotnet ubuntu-dotnet-playwright ubuntu-ruby cow-demo game-2048 rancher-helloworld redirect-server)
images=("${@:-${all_images[@]}}")
severity=CRITICAL,HIGH
ignore_file=.trivyignore.yaml
tag_prefix="check-images-$$"

command -v trivy >/dev/null || { echo "❌ trivy is not installed, see https://github.com/aquasecurity/trivy/releases" >&2; exit 1; }

built=()
containers=()
# removes only what this run created, by name, so that no other image or build cache goes with it
# shellcheck disable=SC2329 # runs from the EXIT trap, which ShellCheck does not follow
cleanup() {
  local c i
  for c in "${containers[@]}"; do docker rm -f "$c" >/dev/null 2>&1 || true; done
  for i in "${built[@]}"; do docker image rm "$i" >/dev/null 2>&1 || true; done
}
trap cleanup EXIT

# prints the base image of a Playwright image, which the CI builds first from the definition of this commit
base_of() {
  case "$1" in
    ubuntu-node-playwright) echo ubuntu-node ;;
    ubuntu-dotnet-playwright) echo ubuntu-dotnet ;;
  esac
}

ref_of() {
  echo "${tag_prefix}/$1:local"
}

# builds without cache and with a fresh base, as the CI does, so that the scan sees the packages a clean build installs
build() {
  local image=$1 base args=(--no-cache --tag "$(ref_of "$1")")
  base=$(base_of "$image")
  if [ -n "$base" ]; then
    if ! docker image inspect "$(ref_of "$base")" >/dev/null 2>&1; then
      build "$base"
    fi
    args+=(--build-arg "BASE_IMAGE=$(ref_of "$base")")
  else
    args+=(--pull)
  fi
  echo "🔨 building $image"
  case "$image" in
    alpine-node | ubuntu-*) docker build --quiet "${args[@]}" --file "src/$image/Dockerfile" . >/dev/null || return 1 ;;
    *) docker build --quiet "${args[@]}" "src/$image" >/dev/null || return 1 ;;
  esac
  built+=("$(ref_of "$image")")
}

# fails on the findings the CI fails on, with the same flags and ignore file, and prints the report only on a failure,
# which shows a scanner error as well, since Trivy exits with 1 for both
# copies the definition under its path from the repository root, as the CI does, so that an ignore file entry names one definition
scan_definition() {
  local folder output rc=0
  folder=$(mktemp -d)
  mkdir -p "$folder/src/$1"
  cp "src/$1/Dockerfile" "$folder/src/$1/Dockerfile"
  output=$(trivy config --disable-telemetry --quiet --format table --severity "$severity" --exit-code 1 --ignorefile "$ignore_file" "$folder" 2>&1) || rc=$?
  rm -rf "$folder"
  if [ "$rc" -ne 0 ]; then
    echo "$output"
  fi
  return "$rc"
}

scan_image() {
  local output rc=0
  output=$(trivy image --disable-telemetry --quiet --format table --severity "$severity" --exit-code 1 --no-progress --ignore-unfixed \
    --pkg-types os,library --ignorefile "$ignore_file" "$(ref_of "$1")" 2>&1) || rc=$?
  if [ "$rc" -ne 0 ]; then
    echo "$output"
  fi
  return "$rc"
}

# runs the tools a pipeline calls, as the user a job gets, uid 1000 in the Ubuntu images and root in the Alpine base
run_runner() {
  local image=$1 expected_uid=1000 tools
  case "$image" in
    alpine-node) expected_uid=0; tools="node --version && npm --version" ;;
    ubuntu-node | ubuntu-node-playwright) tools="node --version && npm --version && pnpm --version && docker --version && terraform version" ;;
    ubuntu-dotnet | ubuntu-dotnet-playwright) tools="dotnet --version && java -version && terraform version" ;;
    ubuntu-ruby) tools="ruby --version && gem --version" ;;
  esac
  docker run --rm --entrypoint sh "$(ref_of "$image")" -c "test \"\$(id -u)\" = $expected_uid && $tools" >/dev/null 2>&1
}

# starts the server, then checks its answer and that no process of the container runs as root
run_demo() {
  local image=$1 path=/ expected=200 name port code users
  case "$image" in
    redirect-server) expected=302 ;;
    game-2048) path=/a/route/of/the/game ;;
  esac
  name="${tag_prefix}-${image}"
  containers+=("$name")
  docker run --detach --name "$name" --publish 127.0.0.1::8080 --env REDIRECT_URL=https://example.org "$(ref_of "$image")" >/dev/null
  port=$(docker port "$name" 8080/tcp | head -n 1 | sed 's/.*://')
  code=000
  for _ in $(seq 1 30); do
    code=$(curl --silent --output /dev/null --write-out '%{http_code}' "http://127.0.0.1:${port}${path}" || true)
    [ "$code" != 000 ] && break
    sleep 0.5
  done
  users=$(docker top "$name" | tail -n +2 | awk '{print $1}' | sort -u | tr '\n' ' ')
  docker rm -f "$name" >/dev/null
  echo "   HTTP $code on $path, processes of uid ${users}"
  [ "$code" = "$expected" ] && [[ " $users" != *" root "* ]] && [[ " $users" != *" 0 "* ]]
}

# runs a runner image as a pipeline job does, and a demo as a client of its server does
run_image() {
  case "$1" in
    alpine-node | ubuntu-*) run_runner "$1" ;;
    *) run_demo "$1" ;;
  esac
}

status=0
for image in "${images[@]}"; do
  [ -f "src/$image/Dockerfile" ] || { echo "❌ $image: no src/$image/Dockerfile" >&2; status=1; continue; }
  if scan_definition "$image"; then
    echo "✅ $image: definition scan"
  else
    echo "❌ $image: definition scan"
    status=1
  fi
  if ! build "$image"; then
    echo "❌ $image: build"
    status=1
    continue
  fi
  if scan_image "$image"; then
    echo "✅ $image: image scan"
  else
    echo "❌ $image: image scan"
    status=1
  fi
  if run_image "$image"; then
    echo "✅ $image: run"
  else
    echo "❌ $image: run"
    status=1
  fi
done
exit "$status"
