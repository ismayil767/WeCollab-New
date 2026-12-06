# Builds the WeCollab API (api/) from the repository root, e.g. for Render with an empty Root Directory.
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src
COPY api/WeCollab.Api.csproj api/
RUN dotnet restore api/WeCollab.Api.csproj
COPY api/ api/
RUN dotnet publish api/WeCollab.Api.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:9.0
WORKDIR /app
COPY --from=build /app .
ENV ASPNETCORE_HTTP_PORTS=10000
EXPOSE 10000
ENTRYPOINT ["dotnet", "WeCollab.Api.dll"]
