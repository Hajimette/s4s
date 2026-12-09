@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

set "TP=Tilesets & Palettes"

set NOHEADER_FILES="Trade Window Top Right.tmx" "Auto Box.tmx"
if not exist "%TP%\dmp" mkdir "%TP%\dmp"
if not exist "Uncompressed\dmp" mkdir "Uncompressed\dmp"
if not exist "Compressed\dmp" mkdir "Compressed\dmp"

echo.

echo Converting MenuTiles.png
"%~dp0Png2Dmp.exe" "MenuTiles.png" -o "%TP%\dmp\MenuTiles.dmp" -po "%TP%\dmp\Palette 1.dmp"
if errorlevel 1 (
    echo   ERROR converting MenuTiles.png
) else (
    echo   Compressing MenuTiles.dmp
    "%~dp0gbalz77tool.exe" compress "%TP%\dmp\MenuTiles.dmp" -o "%TP%\dmp\MenuTiles_compressed.dmp"
    if errorlevel 1 echo   ERROR compressing MenuTiles.dmp
)

for %%F in ("%TP%\*.png") do (
    echo Converting %%~nxF
    "%~dp0Png2Dmp.exe" "%%F" --palette-only -po "%TP%\dmp\%%~nF.dmp"
    if errorlevel 1 echo   ERROR converting %%~nxF
)

echo.
for %%F in ("Uncompressed\*.tmx") do (
    echo Converting %%~nxF
    set "EXTRA="
    for %%X in (%NOHEADER_FILES%) do if /i "%%~nxF"=="%%~X" set "EXTRA=--no-header --no-reverse"
    python tmx2tsa.py "%%F" -o "Uncompressed\dmp\%%~nF.dmp" !EXTRA!
    if errorlevel 1 echo   ERROR converting %%~nxF
)

echo.
for %%F in ("Compressed\*.tmx") do (
    echo Converting %%~nxF
    python tmx2tsa.py "%%F" -o "Compressed\dmp\%%~nF.dmp"
    if errorlevel 1 (
        echo   ERROR converting %%~nxF
    ) else (
        echo   Compressing %%~nF.dmp
        "%~dp0gbalz77tool.exe" compress "Compressed\dmp\%%~nF.dmp" -o "Compressed\dmp\%%~nF_compressed.dmp"
        if errorlevel 1 echo   ERROR compressing %%~nF.dmp
    )
)



echo.
echo Done.
endlocal
pause
