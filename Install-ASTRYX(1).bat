@echo off
setlocal EnableExtensions
 title Install ASTRYX
set "TARGET=C:\Users\Hi\OneDrive\Documents\ASTRYX"
set "ZIP=%~dp0ASTRYX-Complete-Project.zip"
set "TEMP_DIR=%TEMP%\ASTRYX_Install_%RANDOM%%RANDOM%"

echo.
echo ========================================
echo          ASTRYX Project Installer
echo ========================================
echo.
if not exist "%ZIP%" (
  echo ERROR: ASTRYX-Complete-Project.zip was not found beside this BAT file.
  echo Put the ZIP and this BAT file in the same folder, then run it again.
  echo.
  pause
  exit /b 1
)

if not exist "%TARGET%" mkdir "%TARGET%"
if errorlevel 1 (
  echo ERROR: Could not create the target folder:
  echo %TARGET%
  pause
  exit /b 1
)

mkdir "%TEMP_DIR%" >nul 2>&1
if errorlevel 1 (
  echo ERROR: Could not create a temporary extraction folder.
  pause
  exit /b 1
)

echo Extracting ASTRYX project...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '%ZIP%' -DestinationPath '%TEMP_DIR%' -Force"
if errorlevel 1 (
  echo ERROR: Extraction failed.
  rmdir /s /q "%TEMP_DIR%" >nul 2>&1
  pause
  exit /b 1
)

if not exist "%TEMP_DIR%\ASTRYX\index.html" (
  echo ERROR: The ZIP does not contain the expected ASTRYX\index.html file.
  rmdir /s /q "%TEMP_DIR%" >nul 2>&1
  pause
  exit /b 1
)

echo Copying files to:
echo %TARGET%
robocopy "%TEMP_DIR%\ASTRYX" "%TARGET%" /E /R:2 /W:2 /NFL /NDL /NJH /NJS /NP >nul
set "RC=%ERRORLEVEL%"
rmdir /s /q "%TEMP_DIR%" >nul 2>&1
if %RC% GEQ 8 (
  echo ERROR: Some files could not be copied. Robocopy code: %RC%
  pause
  exit /b %RC%
)

echo.
echo SUCCESS: ASTRYX files are now in:
echo %TARGET%
echo.
echo Main website file:
echo %TARGET%\public\index.html
echo.
echo To run the full website with the AI backend:
echo   1. Open Command Prompt in the ASTRYX folder.
echo   2. Run: npm install
 echo   3. Copy .env.example to .env and add your private API key.
echo   4. Run: npm start
 echo   5. Open http://localhost:3000
 echo.
start "" "%TARGET%"
pause
exit /b 0
