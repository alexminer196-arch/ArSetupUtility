@echo off
cls
echo ===================================================
echo       COMPILING ARISTOTEL OS FAMILY SYSTEMS        
echo ===================================================

:: 1. Компиляция загрузчика (512 байт MBR)
echo [1/3] Compiling bootloader (boot.asm)...
nasm -f bin boot.asm -o boot.bin
if %errorlevel% neq 0 (
    echo [ERROR] Failed to compile boot.asm!
    pause
    exit /b
)

:: 2. Компиляция ядра
echo [2/3] Compiling main kernel (kernel.asm)...
nasm -f bin kernel.asm -o kernel.bin
if %errorlevel% neq 0 (
    echo [ERROR] Failed to compile kernel.asm!
    pause
    exit /b
)

:: 3. Склеивание в правильный образ диска .img
echo [3/3] Merging binaries into flash-ready .img file...
copy /b boot.bin + kernel.bin os_image.img > nul
echo.
echo [SUCCESS] os_image.img is ready for Rufus!
echo ---------------------------------------------------

:: 4. Запуск в QEMU для проверки
echo Starting QEMU Emulator...
set QEMU_PATH="C:\Program Files\qemu\qemu-system-i386.exe"

if exist %QEMU_PATH% (
    %QEMU_PATH% -drive file=os_image.img,format=raw,index=0,media=disk
) else (
    echo [WARNING] QEMU not found at C:\Program Files\qemu\
)

echo.
pause
