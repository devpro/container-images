# Ubuntu Ruby

Ruby environment for Bundler installs and the quality checks of Puppet modules, in a CI job or on a workstation.

## Content

- Ruby of Ubuntu, with its headers, `g++`, `make` and `libffi-dev` to build the native extensions of gems
- git, curl, gawk, jq and unzip

Bundler is not included: the Bundler action of github-workflow-parts installs a pinned release and verifies its SHA256.

Steps run as `runner` (uid 1000), not root, with the `C.UTF-8` locale.

## Usage

```bash
docker run --rm -v "$PWD":/src -w /src ghcr.io/devpro/ubuntu-ruby ruby --version
```

## Build

```bash
docker build -t ubuntu-ruby src/ubuntu-ruby
```
