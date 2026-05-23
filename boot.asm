org 0x7C00

bits 16

; Базовые адреса памяти
KERNEL_SEG  equ 0x1000      
KERNEL_OFF  equ 0x0000      

start:
    ; СТРОГО 3 БАЙТА: Короткий прыжок в обход таблицы BPB
    jmp short .init_env
    nop

; --- Стандартный блок выравнивания BPB для режима USB-HDD/Auto ---
db 'MSDOS5.0'               ; Имитируем загрузчик DOS для совместимости
dw 512                      
db 1                        
dw 1                        
db 2                        
dw 224                      
dw 2880                     
db 0xF0                     
dw 9                        
dw 18                       
dw 2                        
dd 0                        
dd 0                        
db 0x80                     ; Жестко указываем BIOS, что это жесткий диск (C:)
db 0x00                     
db 0x29                     
dd 0x99999999               
db 'ARISTOTELOS'            
db 'FAT12   '               

.init_env:
    ; Сброс флагов и аппаратная инициализация сегментов ОЗУ
    cld
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov sp, 0x7C00          ; Безопасная вершина стека
    sti

    ; Сохраняем переданный от BIOS номер устройства
    mov [boot_drive], dl

    ; --- СБРОС КОНТРОЛЛЕРА ДИСКА ---
    xor ax, ax
    mov dl, [boot_drive]
    int 0x13
    jc .disk_fallback

    ; --- ЧТЕНИЕ ЯДРА (20 СЕКТОРОВ) ---
    mov ax, KERNEL_SEG
    mov es, ax              
    mov bx, KERNEL_OFF      ; ES:BX = 0x1000:0000

    mov ah, 0x02            ; Функция чтения секторов
    mov al, 20              ; Размер нашего ядра
    mov ch, 0               ; Цилиндр 0
    mov cl, 2               ; Начинаем со 2-го сектора (сразу после boot.asm)
    mov dh, 0               ; Головка 0
    mov dl, [boot_drive]    
    int 0x13
    jnc .successful_boot

.disk_fallback:
    ; Если BIOS закапризничал, делаем вторую попытку с принудительным сбросом
    xor ax, ax
    mov dl, [boot_drive]
    int 0x13
    
    mov ah, 0x02
    mov al, 20
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]
    int 0x13
    jc .hardware_halt       ; Если и тут сбой — вешаем процессор

.successful_boot:
    ; Передаем управление нашему ядру kernel.asm
    mov dl, [boot_drive]    ; Возвращаем номер диска в DL
    jmp KERNEL_SEG:KERNEL_OFF

.hardware_halt:
    mov si, err_msg
.print_loop:
    lodsb
    or al, al
    jz .die
    mov ah, 0x0E
    mov bh, 0x00
    mov bl, 0x07
    int 0x10
    jmp .print_loop
.die:
    hlt
    jmp .die

; Переменные загрузчика с жестким выравниванием
align 2
boot_drive db 0
err_msg    db 'BOOT ERROR: Sector read failure.', 0

; Сигнатура MBR (строго 512 байт)
times 510-($-$$) db 0
dw 0xAA55
