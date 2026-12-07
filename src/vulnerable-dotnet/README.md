# Vulnerable .NET

Minimal ASP.NET Core API for security workshops on runtime vulnerability validation.

It is vulnerable on purpose, and a scan finding on it is expected:

- The .NET 8.0.4 runtime comes from the Ubuntu 24.04 release pocket, with no later fix.
  The process starts with `/usr/lib/dotnet/dotnet`, so its main executable belongs to the OS package `dotnet-host-8.0`.
- `Newtonsoft.Json` stays at 12.0.3, and `GET /` loads it.
- With `COMMAND_TOKEN` set, `POST /command` runs its body with `/bin/sh -c` as a child of the app, when the `X-Command-Token` header matches.
  Without `COMMAND_TOKEN`, the endpoint does not exist.

The image is for `linux/amd64` only, because `archive.ubuntu.com` has no other architecture.
It runs as `ubuntu` (UID 1000) and listens on port 8080.

## Deployment

Build the container image:

```bash
docker build --platform linux/amd64 -t ghcr.io/devpro/vulnerable-dotnet:8.0.4 .
```

Test the image:

```bash
docker run --rm --name vulnerable-dotnet -p 8080:8080 ghcr.io/devpro/vulnerable-dotnet:8.0.4
curl http://localhost:8080/
```

Test the command endpoint, only in an isolated environment:

```bash
docker run --rm --name vulnerable-dotnet -p 127.0.0.1:8080:8080 -e COMMAND_TOKEN=<token> ghcr.io/devpro/vulnerable-dotnet:8.0.4
curl -X POST -H 'X-Command-Token: <token>' --data-binary 'id' http://localhost:8080/command
```

Login container image registry (GitHub packages, with a classic personal access token with write:packages permissions)

```bash
docker login ghcr.io
```

Publish the image:

```bash
docker push ghcr.io/devpro/vulnerable-dotnet:8.0.4
```

Make sure the package is public, from the GitHub profile.
