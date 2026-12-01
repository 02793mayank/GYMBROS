@echo off
echo Starting gymBro...
echo 1. Starting Backend API on port 3000...
start "gymBro API" cmd /k "cd /d %~dp0api && node --env-file=..\.env server.js"

echo 2. Starting Frontend Web Client on port 5173...
start "gymBro Web" cmd /k "cd /d %~dp0frontend && npm run dev -- --port 5173"

timeout /t 3 /nobreak >nul
echo 3. Opening gymBro in your default browser...
start http://localhost:5173

echo gymBro is running at http://localhost:5173
pause
