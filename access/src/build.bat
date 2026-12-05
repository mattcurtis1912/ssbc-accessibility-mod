@echo off
rem Builds access\ssbc_access.dll (32-bit, the game is a 32-bit program).
setlocal
set "VCVARS=C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvarsall.bat"
if not exist "%VCVARS%" set "VCVARS=C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvarsall.bat"
call "%VCVARS%" x86 >nul || exit /b 1
cd /d "%~dp0"
cl /nologo /O2 /W3 /LD ssbc_access.c /Fe:..\ssbc_access.dll /link /DEF:ssbc_access.def ole32.lib oleaut32.lib user32.lib || exit /b 1
del /q ssbc_access.obj ..\ssbc_access.exp ..\ssbc_access.lib 2>nul
echo Built ..\ssbc_access.dll
