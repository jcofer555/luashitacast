@echo off
setlocal

rem Copies the LuAshitacast files from this folder into the game's LuAshitacast folders.
rem   common\*      -> LuAshitacast\common   (always)
rem   *.lua here    -> the character folder you pick (job files + settings.lua)
rem Files are copied over the old ones. Nothing in the destination is deleted.

set "SRC=%~dp0"
if "%SRC:~-1%"=="\" set "SRC=%SRC:~0,-1%"
set "BASE=C:\Users\jcofer555\Desktop\HorizonXI\Game\config\addons\LuAshitacast"
set "FAILED=0"

rem Stop if the source looks wrong
if not exist "%SRC%\common\gcinclude-rag.lua" (
    echo ERROR: %SRC%\common\gcinclude-rag.lua was not found.
    echo Run this from the claude_files folder. Nothing was copied.
    pause
    exit /b 1
)

echo Copy job files to which character?
echo   1 = Jcofer_177316
echo   2 = Jcoferbastok_183506
echo   3 = Jcoferwindurst_186031
echo   4 = All three
echo   5 = None (common only)
choice /c 12345 /n /m "Choose 1-5: "
set "PICK=%errorlevel%"

call :copycommon

if "%PICK%"=="1" call :copyjob "Jcofer_177316"
if "%PICK%"=="2" call :copyjob "Jcoferbastok_183506"
if "%PICK%"=="3" call :copyjob "Jcoferwindurst_186031"
if "%PICK%"=="4" (
    call :copyjob "Jcofer_177316"
    call :copyjob "Jcoferbastok_183506"
    call :copyjob "Jcoferwindurst_186031"
)

echo.
if "%FAILED%"=="0" (
    echo Done.
) else (
    echo Finished with errors. See the messages above.
)
pause
exit /b %FAILED%

:copycommon
echo.
echo Copying common files to %BASE%\common
robocopy "%SRC%\common" "%BASE%\common" /E /R:1 /W:1 /NJH /NJS /NP /NDL
if errorlevel 8 (
    echo ERROR: Copy failed for %BASE%\common
    set "FAILED=1"
)
exit /b 0

:copyjob
set "DST=%BASE%\%~1"
echo.
echo Copying job files to %DST%
if not exist "%DST%\" (
    echo ERROR: Folder not found: %DST%
    set "FAILED=1"
    exit /b 0
)
robocopy "%SRC%" "%DST%" *.lua /R:1 /W:1 /NJH /NJS /NP /NDL
if errorlevel 8 (
    echo ERROR: Copy failed for %DST%
    set "FAILED=1"
)
exit /b 0
