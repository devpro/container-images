# 2048 game

[![Docker Image Version](https://img.shields.io/docker/v/devprofr/game-2048?label=Docker)](https://hub.docker.com/r/devprofr/game-2048)

💡 This is a hard fork of [gabrielecirulli/2048](https://github.com/gabrielecirulli/2048) which hasn't been updated since 2017.

This is the source code of 2048 game application.

## How to edit

The CSS comes from the SCSS files in `style/`: `main.scss` and others.
`main.css` is generated, so it is not edited.

The `sass` gem compiles the SCSS files, and `gem install sass` installs it once Ruby is installed.
This command runs SASS:

```bash
sass --unix-newlines --watch style/main.scss
```

SASS compiles the CSS again on each change.

## How to run locally

Build a new container image:

```bash
docker build . -t devprofr/game2048:local --no-cache
```

Run a container locally:

```bash
docker run --rm -p 8080:8080 devprofr/game2048:local
```

Open [localhost:8080](http://localhost:8080) and enjoy 😁

## How to deploy

The recommended way to deploy and run is through Helm with the [associated chart](https://github.com/devpro/helm-charts/tree/main/charts/game-2048).
