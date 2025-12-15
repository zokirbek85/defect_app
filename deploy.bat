@echo off
REM Deployment script for Windows
REM Server: erp.maxdoors.uz (45.138.159.195)

echo ========================================
echo    Deployment to erp.maxdoors.uz
echo ========================================
echo.

REM Configuration
set SERVER_IP=45.138.159.195
set SERVER_USER=root
set DOMAIN=erp.maxdoors.uz

REM Step 1: Build Flutter web app
echo [1/4] Building Flutter web app...
echo.
call flutter clean
call flutter pub get
call flutter build web --release

if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Build failed!
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Build completed!
echo.

REM Step 2: Create ZIP package
echo [2/4] Creating deployment package...
echo.

cd build\web
tar -a -c -f ..\..\defect_app_web.zip *
cd ..\..

if exist defect_app_web.zip (
    echo [SUCCESS] Package created: defect_app_web.zip
) else (
    echo [ERROR] Failed to create package!
    pause
    exit /b 1
)

echo.
echo ========================================
echo   Package ready for upload!
echo ========================================
echo.
echo Next steps:
echo.
echo 1. Upload 'defect_app_web.zip' to server using WinSCP or similar tool
echo 2. SSH to server: ssh %SERVER_USER%@%SERVER_IP%
echo 3. Run the server deployment commands (see DEPLOYMENT_GUIDE.md)
echo.
echo Or use manual SCP upload:
echo scp defect_app_web.zip %SERVER_USER%@%SERVER_IP%:/tmp/
echo.

pause
