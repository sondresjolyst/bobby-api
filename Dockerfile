# See https://aka.ms/customizecontainer to learn how to customize your debug container and how Visual Studio uses this Dockerfile to build your images for faster debugging.

# This stage is used when running from VS in fast mode (Default for Debug configuration)
FROM mcr.microsoft.com/dotnet/aspnet:11.0.1@sha256:5cc5fe85eb117efd296c76547c44d24ff2aea1e90000a881f0a1c15748efda60 AS base
WORKDIR /app
EXPOSE 7297

# This stage is used to build the service project
FROM mcr.microsoft.com/dotnet/sdk:11.0.101@sha256:2a660309f71c98a08ed4f643fa97af262918c1ceb692121c05b08ad9b5e36e01 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /src
COPY ["bobby-api.csproj", "."]
RUN dotnet restore "./bobby-api.csproj"
COPY . .
WORKDIR "/src/."
RUN dotnet build "./bobby-api.csproj" -c $BUILD_CONFIGURATION -o /app/build

# This stage is used to publish the service project to be copied to the final stage
FROM build AS publish
ARG BUILD_CONFIGURATION=Release
RUN dotnet publish "./bobby-api.csproj" -c $BUILD_CONFIGURATION -o /app/publish /p:UseAppHost=false

# This stage is used in production or when running from VS in regular mode (Default when not using the Debug configuration)
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENV ASPNETCORE_URLS="http://*:7297"
USER app
ENTRYPOINT ["dotnet", "bobby-api.dll"]