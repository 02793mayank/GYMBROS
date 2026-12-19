@echo off
if not exist "%~dp0gymBro\start-gymBro.bat" (
    echo [ERROR] Could not find "%~dp0gymBro\start-gymBro.bat".
    pause
    exit /b 1
)
call "%~dp0gymBro\start-gymBro.bat" %*
