# builds with the Microsoft SDK, because the runtime comes from Ubuntu packages that have no SDK
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build

WORKDIR /src
COPY VulnerableDotnet.csproj ./
RUN dotnet restore
COPY Program.cs ./
RUN dotnet publish --configuration Release --output /out --no-restore

# uses the Ubuntu 24.04 image of its release week, so that the packages match the release pocket
FROM ubuntu:noble-20240423

# keeps only the release pocket, so that apt installs the .NET 8.0.4 of April 2024 and none of its fixes
# ca-certificates lets the Wiz Sensor reach its backend when it wraps the app
RUN printf '%s\n' 'Types: deb' 'URIs: http://archive.ubuntu.com/ubuntu/' 'Suites: noble' 'Components: main' \
      'Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg' > /etc/apt/sources.list.d/ubuntu.sources \
  && apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates \
    aspnetcore-runtime-8.0=8.0.4-0ubuntu1 dotnet-runtime-8.0=8.0.4-0ubuntu1 \
    dotnet-hostfxr-8.0=8.0.4-0ubuntu1 dotnet-host-8.0=8.0.4-0ubuntu1 \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY --from=build /out ./

ENV ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080
USER ubuntu

# names the executable of the dotnet-host-8.0 package, so that it is the main executable of the process
ENTRYPOINT ["/usr/lib/dotnet/dotnet", "/app/VulnerableDotnet.dll"]
