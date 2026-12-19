# Ruby environment: Bundler installs and the quality checks of Puppet modules.
# Bundler is not included: the Bundler action of github-workflow-parts installs a pinned release, checked by its SHA256.

# The userland a job's scripts run on (uutils coreutils, dash, bash, grep) is the one ubuntu-latest runs, so a script failing there fails here first.
ARG UBUNTU_VERSION=26.04

FROM ubuntu:${UBUNTU_VERSION}

# ruby-dev, g++, make and libffi-dev build the native extensions of gems, fiddle for example, which OpenVox needs.
# git is what every checkout calls, jq is what scripts read JSON with, curl downloads the pinned releases of the composite actions.
# gawk is the awk of a hosted runner, taking over from the mawk of the Ubuntu base through a higher alternatives priority, so an awk script meets the same dialect.
# The Ubuntu image is rebuilt less often than Ubuntu publishes security fixes, which an image scan reports.
# pebble comes with the Ubuntu base outside any package, so no upgrade patches it, and no job calls it, so it goes rather than carry the Go findings of its build.
RUN apt-get update \
  && apt-get upgrade -y \
  && apt-get install -y --no-install-recommends ca-certificates curl g++ gawk git jq libffi-dev make ruby ruby-dev unzip \
  && rm -rf /var/lib/apt/lists/* \
  && rm /usr/bin/pebble

# Ruby reads files in the encoding of the locale, so a UTF-8 file fails to parse without the UTF-8 locale of a hosted runner.
ENV LANG=C.UTF-8

# Steps run as an ordinary user, as on a hosted runner, which keeps a job from owning the machine it runs on.
# The uid is 1000, the first user of a Linux or WSL host, so a workspace that user created is writable from inside.
RUN usermod --login runner --home /home/runner --move-home --groups '' ubuntu \
  && groupmod --new-name runner ubuntu
USER runner
