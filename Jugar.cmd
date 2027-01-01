@echo off
setlocal
set "motor=%USERPROFILE%\Desktop\Godot_v4.8-stable_win64.exe"
if not exist "%motor%" (
    echo No se encuentra Godot en "%motor%".
    pause
    exit /b 1
)
start "BEYBLADEX" "%motor%" --path "%~dp0beebladex" --log-file "%~dp0partida.log" -- --traza-mando
