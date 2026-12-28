@echo off
setlocal
set "pico=%ProgramFiles(x86)%\PICO-8\pico8.exe"
if not exist "%pico%" set "pico=%ProgramFiles%\PICO-8\pico8.exe"
if not exist "%pico%" (
 echo PICO-8 was not found. Open PICO-8 and drag games\glowwing.p8 into its window.
 pause
 exit /b 1
)
start "" "%pico%" -windowed 1 -width 768 -height 768 -run "%~dp0games\glowwing.p8"
