@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

echo === Сборка HydraWin7.exe (Hydra Win7, Windows 7 SP1 x64) ===

where python >nul 2>nul
if errorlevel 1 (
    echo [Ошибка] Python 3.8 не найден в PATH.
    pause
    exit /b 1
)

python -m pip install --upgrade "pip<25.1"
python -m pip install "pyinstaller==5.13.2" "Pillow==10.4.0" libtorrent
if errorlevel 1 (
    echo [Предупреждение] Не все зависимости установлены — проверьте вывод выше.
)

if exist build rmdir /s /q build

python -m PyInstaller --noconfirm --clean --onefile --windowed --name HydraWin7 ^
    --icon assets\app.ico ^
    --add-binary "vendor\vc140_win7_x64\msvcp140.dll;." ^
    --add-binary "vendor\vc140_win7_x64\vcruntime140.dll;." ^
    --add-binary "vendor\vc140_win7_x64\vcruntime140_1.dll;." ^
    --collect-all libtorrent ^
    launcher.py
if errorlevel 1 (
    echo [Ошибка] Сборка не удалась.
    pause
    exit /b 1
)

echo.
echo Готово: dist\HydraWin7.exe
pause
