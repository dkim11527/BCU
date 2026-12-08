@echo off
setlocal
cd /d "%~dp0"
where dotnet >nul 2>&1 || (echo Install .NET 8 SDK: https://dotnet.microsoft.com/download/dotnet/8.0 & exit /b 1)
set "OUT=%CD%\bin\Windows11-x64"
set "STAGE=%CD%\bin\Windows11-x64-staging"
if exist "%STAGE%" rmdir /s /q "%STAGE%"
if exist "%STAGE%" exit /b 1
for %%P in (BCU-console OculusHelper ScriptHelper SteamHelper StoreAppHelper UninstallerAutomatizer UniversalUninstaller WinUpdateHelper BulkCrapUninstaller) do (
  dotnet publish "source\%%P\%%P.csproj" -c Release -r win-x64 --self-contained true -p:Platform=x64 -p:PublishSingleFile=false -p:PublishTrimmed=false -o "%STAGE%"
  if errorlevel 1 goto failed
)
for %%E in (BCUninstaller BCU-console OculusHelper ScriptHelper SteamHelper StoreAppHelper UninstallerAutomatizer UniversalUninstaller WinUpdateHelper) do (
  if not exist "%STAGE%\%%E.exe" (echo Missing %%E.exe & goto failed)
)
if exist "%OUT%" (echo Move or rename existing "%OUT%" before publishing the new build. & goto failed)
move "%STAGE%" "%OUT%" >nul
if errorlevel 1 goto failed
echo Build completed: "%OUT%\BCUninstaller.exe"
exit /b 0
:failed
echo Build failed. Do not run files in the staging directory.
exit /b 1
