FROM mcr.microsoft.com/dotnet/sdk:11.0 AS build
WORKDIR /src

COPY Postgresto.ApiHelper/Postgresto.ApiHelper.csproj Postgresto.ApiHelper/
RUN dotnet restore Postgresto.ApiHelper/Postgresto.ApiHelper.csproj

COPY Postgresto.ApiHelper/ Postgresto.ApiHelper/
RUN dotnet publish Postgresto.ApiHelper/Postgresto.ApiHelper.csproj \
    --configuration Release \
    --output /app/publish \
    --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:11.0 AS final
WORKDIR /app
ENV ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080
COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "Postgresto.ApiHelper.dll"]
