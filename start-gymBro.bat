@echo off
setlocal
set "ROOT=%~dp0"

if not exist "%ROOT%api\server.js" (
    echo [ERROR] Could not find "%ROOT%api\server.js".
    echo Make sure you are running start-gymBro.bat from the main gymBro project folder.
    goto :fail
)
if not exist "%ROOT%frontend\package.json" (
    echo [ERROR] Could not find "%ROOT%frontend\package.json".
    echo Make sure you are running start-gymBro.bat from the main gymBro project folder.
    goto :fail
)

echo ========================================
echo   gymBro One-Click Setup ^& Launcher
echo ========================================
echo.

:check_node
where node >nul 2>&1
if not errorlevel 1 goto :verify_node_version

if exist "%ProgramFiles%\nodejs\node.exe" (
    set "PATH=%ProgramFiles%\nodejs;%PATH%"
    goto :verify_node_version
)
if exist "%LocalAppData%\Programs\nodejs\node.exe" (
    set "PATH=%LocalAppData%\Programs\nodejs;%PATH%"
    goto :verify_node_version
)

echo [1/4] Node.js not found. Attempting automatic install via winget...
where winget >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Node.js is not installed and winget is unavailable.
    echo Please install Node.js LTS ^(v22+^) from https://nodejs.org and re-run this file.
    goto :fail
)

winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
if errorlevel 1 (
    echo [ERROR] Automatic Node.js installation failed.
    echo Please install Node.js LTS ^(v22+^) manually from https://nodejs.org and re-run this file.
    goto :fail
)

if exist "%ProgramFiles%\nodejs\node.exe" set "PATH=%ProgramFiles%\nodejs;%PATH%"
if exist "%LocalAppData%\Programs\nodejs\node.exe" set "PATH=%LocalAppData%\Programs\nodejs;%PATH%"
where node >nul 2>&1
if errorlevel 1 (
    echo [INFO] Node.js was installed. Please close this window and double-click start-gymBro.bat again.
    goto :fail
)

:verify_node_version
node -e "const [a,b]=process.versions.node.split('.').map(Number); if(a<20||(a===20&&b<19)||a===21||(a===22&&b<12))process.exit(1)" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Your Node.js version is too old:
    node -v
    echo gymBro requires Node.js ^20.19.0 or ^>=22.12.0.
    echo Please update Node.js from https://nodejs.org and re-run this file.
    goto :fail
)
where npm >nul 2>&1
if errorlevel 1 (
    echo [ERROR] npm was not found in PATH. Please reinstall Node.js from https://nodejs.org.
    goto :fail
)

:check_env
if not exist "%ROOT%.env" (
    echo [2/4] Creating default .env configuration...
    (
        echo # gymBro Local Host Environment
        echo RP_ID=localhost
        echo ORIGIN=http://localhost:5173
        echo WEB_PORT=5173
        echo RP_NAME=gymBro
        echo PORT=3000
        echo DATA_DIR=./data
        echo COACH_CREDENTIAL_DIR=./coach-auth
        echo.
        echo # Authentication ^& Admin
        echo FIRST_USER_ADMIN=1
        echo ALLOW_GUEST=1
        echo PASSWORD_LOGIN=1
        echo.
        echo # Dev Proxy
        echo API_TARGET=http://127.0.0.1:3000
        echo API_ORIGIN=http://localhost:5173
    ) > "%ROOT%.env"
)

:check_deps
if not exist "%ROOT%api\node_modules\@simplewebauthn\server" (
    echo [3/4] Installing backend dependencies ^(first-time setup^)...
    pushd "%ROOT%api"
    call npm install
    if errorlevel 1 (
        popd
        echo [ERROR] Failed to install backend dependencies.
        goto :fail
    )
    popd
)

if not exist "%ROOT%frontend\node_modules\vite" (
    echo [3/4] Installing frontend dependencies ^(first-time setup^)...
    pushd "%ROOT%frontend"
    call npm install
    if errorlevel 1 (
        popd
        echo [ERROR] Failed to install frontend dependencies.
        goto :fail
    )
    popd
)

:start_servers
echo [4/4] Starting gymBro...

netstat -ano | findstr /C:"LISTENING" | findstr /C:":3000 " >nul 2>&1
if errorlevel 1 (
    echo   - Starting Backend API on port 3000...
    start "gymBro API" /D "%ROOT%api" cmd /k "node --env-file=..\.env server.js"
) else (
    echo   - Backend API is already running on port 3000.
)

netstat -ano | findstr /C:"LISTENING" | findstr /C:":5173 " >nul 2>&1
if errorlevel 1 (
    echo   - Starting Frontend Web Client on port 5173...
    start "gymBro Web" /D "%ROOT%frontend" cmd /k "npm run dev -- --port 5173"
) else (
    echo   - Frontend Web Client is already running on port 5173.
)

echo Waiting for web server on port 5173...
for /L %%i in (1,1,30) do (
    netstat -ano | findstr /C:"LISTENING" | findstr /C:":5173 " >nul 2>&1 && goto :ready
    ping -n 2 127.0.0.1 >nul
)

:ready
echo Opening gymBro in your default browser...
start "" "http://localhost:5173"

echo.
echo gymBro is running at http://localhost:5173
if /I not "%~1"=="silent" pause
exit /b 0

:fail
echo.
if /I not "%~1"=="silent" pause
exit /b 1
