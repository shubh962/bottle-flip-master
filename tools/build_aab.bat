@echo off
REM Builds the Play Store bundle.  Double-click or run: tools\build_aab.bat
cd /d "%~dp0\.."
call flutter pub get || exit /b 1
call flutter build appbundle --release || exit /b 1
echo.
echo DONE -^>  build\app\outputs\bundle\release\app-release.aab   (upload this file to Google Play Console)
pause
