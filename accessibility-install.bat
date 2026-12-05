@echo off
rem Installs the Smash Crusade accessibility mod.
rem Put this file and the access folder in the game folder (the one with SSBC.exe), then run it.
setlocal
title Smash Crusade accessibility mod - install
set "HERE=%~dp0"
set "GAME="
if exist "%HERE%SSBC.exe" set "GAME=%HERE%"
if not defined GAME if exist "%HERE%..\SSBC.exe" set "GAME=%HERE%..\"
if not defined GAME goto nogame
if not exist "%GAME%event\events.txt" goto noevents
if not exist "%HERE%access\init.gml" goto nomod

rem If the zip was unpacked into its own folder inside the game folder, copy the mod across.
if exist "%HERE%SSBC.exe" goto copied
xcopy "%HERE%access" "%GAME%access\" /E /I /Y /Q >nul
:copied
if not exist "%GAME%access\init.gml" goto copyfail

findstr /c:"access/init.gml" "%GAME%event\events.txt" >nul
if not errorlevel 1 goto already

if not exist "%GAME%event\events.txt.original-backup" copy /y "%GAME%event\events.txt" "%GAME%event\events.txt.original-backup" >nul
echo.>>"%GAME%event\events.txt"
type "%GAME%access\events-addition.txt">>"%GAME%event\events.txt"
findstr /c:"access/init.gml" "%GAME%event\events.txt" >nul
if errorlevel 1 goto writefail

echo The accessibility mod is installed.
echo Start the game. At the main menu it says "Accessibility mod ready".
echo Press F2 on any screen to hear its keys.
goto done

:already
echo The accessibility mod was already installed. Nothing was changed.
echo If you just copied in a newer version, it is ready to use.
goto done

:nogame
echo Could not find SSBC.exe.
echo Put this file and the access folder in the Super Smash Crusade game folder,
echo the folder that contains SSBC.exe, and run it again.
goto done

:noevents
echo Found SSBC.exe but not the file event\events.txt.
echo This mod needs Super Smash Bros. Crusade version 0.9.5.
goto done

:nomod
echo The access folder is missing. Unzip the whole download, then run this again.
goto done

:copyfail
echo Could not copy the access folder into the game folder.
echo Try copying it by hand, then run this again.
goto done

:writefail
echo Could not change event\events.txt. If the game is running, close it and try again.
goto done

:done
echo.
pause
