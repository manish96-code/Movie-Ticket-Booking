@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
echo ========================================================
echo   Building CinemaExpress.exe using jpackage...
echo ========================================================
where jpackage >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] jpackage not found in PATH!
    echo Please install JDK 17 or higher from https://adoptium.net/
    pause
    exit /b 1
)

if not exist "dist" mkdir dist
if not exist "bin" mkdir bin

echo [1/3] Compiling Java sources...
if exist sources.txt del sources.txt
for /r src %%F in (*.java) do (
    set "SRC_PATH=%%F"
    set "SRC_PATH=!SRC_PATH:\=/!"
    echo "!SRC_PATH!">>sources.txt
)
javac -encoding UTF-8 -cp "lib\*" -d bin @sources.txt
if %errorlevel% neq 0 (
    del sources.txt 2>nul
    echo [ERROR] Compilation failed!
    pause
    exit /b 1
)
del sources.txt 2>nul

if exist "assets" xcopy /e /i /y "assets" "bin\assets" >nul

echo [2/3] Packaging CinemaExpress.jar and bundling dependencies...
if exist "build_input" rmdir /s /q "build_input"
mkdir build_input
copy /y "lib\*.jar" "build_input\" >nul
jar cfe build_input\CinemaExpress.jar com.cinemats.Main -C bin .
if %errorlevel% neq 0 (
    rmdir /s /q "build_input" 2>nul
    echo [ERROR] Failed to create CinemaExpress.jar!
    pause
    exit /b 1
)
copy /y "build_input\CinemaExpress.jar" "dist\CinemaExpress.jar" >nul

if exist "dist\CinemaExpress" rmdir /s /q "dist\CinemaExpress"

echo [3/3] Packaging CinemaExpress.exe...
jpackage --type app-image -d dist -n CinemaExpress ^
    --icon assets\icon.ico ^
    --main-class com.cinemats.Main ^
    --main-jar CinemaExpress.jar ^
    -i build_input
rmdir /s /q "build_input" 2>nul

if exist "db.properties" copy /y "db.properties" "dist\CinemaExpress\" >nul
if exist "whatsapp.properties" copy /y "whatsapp.properties" "dist\CinemaExpress\" >nul
if exist "assets" xcopy /e /i /y "assets" "dist\CinemaExpress\assets" >nul

echo Creating Desktop shortcut...
powershell -NoProfile -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut([Environment]::GetFolderPath('Desktop') + '\Cinema Express.lnk'); $s.TargetPath = '%~dp0dist\CinemaExpress\CinemaExpress.exe'; $s.WorkingDirectory = '%~dp0dist\CinemaExpress'; if (Test-Path '%~dp0assets\icon.ico') { $s.IconLocation = '%~dp0assets\icon.ico'; } $s.Save()" 2>nul

echo.
echo [SUCCESS] Windows executable created inside dist\CinemaExpress\CinemaExpress.exe!
pause
