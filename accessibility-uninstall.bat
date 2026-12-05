@echo off
rem Turns the Smash Crusade accessibility mod off by removing its two lines from event\events.txt.
setlocal
title Smash Crusade accessibility mod - uninstall
set "HERE=%~dp0"
set "GAME="
if exist "%HERE%SSBC.exe" set "GAME=%HERE%"
if not defined GAME if exist "%HERE%..\SSBC.exe" set "GAME=%HERE%..\"
if not defined GAME goto nogame
if not exist "%GAME%event\events.txt" goto notinstalled

findstr /c:"access/init.gml" "%GAME%event\events.txt" >nul
if errorlevel 1 goto notinstalled

findstr /v /c:"access/init.gml" /c:"// Accessibility mod (speech" "%GAME%event\events.txt" > "%GAME%event\events.txt.tmp"
if errorlevel 2 goto writefail
move /y "%GAME%event\events.txt.tmp" "%GAME%event\events.txt" >nul
findstr /c:"access/init.gml" "%GAME%event\events.txt" >nul
if not errorlevel 1 goto writefail

echo The accessibility mod is turned off. The game is back to normal.
echo You can also delete the access folder, or run the installer again to turn it back on.
goto done

:notinstalled
echo The accessibility mod is not installed in this game folder. Nothing was changed.
goto done

:nogame
echo Could not find SSBC.exe. Run this from the Super Smash Crusade game folder.
goto done

:writefail
if exist "%GAME%event\events.txt.tmp" del "%GAME%event\events.txt.tmp"
echo Could not change event\events.txt. If the game is running, close it and try again.
goto done

:done
echo.
pause
