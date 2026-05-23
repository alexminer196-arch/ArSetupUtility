; =============================================================================
; МОДУЛЬ СИСТЕМНЫХ НАСТРОЕК (sysconf.asm) — С ФУНКЦИЕЙ ФОРМАТА ЧАСОВ
; =============================================================================

SYS_ITEMS_COUNT equ 3

sysconf_init:
    mov byte [sys_selected], 0

sys_menu_refresh:
    call clear_to_blue
    call draw_top_bar

    mov si, msg_sys_title
    mov dx, 0x0305
    call print_text

.redraw_sys:
    ; Пункт 0: Инфо о железе
    mov dx, 0x0505
    mov si, msg_sys_1
    cmp byte [sys_selected], 0
    je .draw_s0_sel
    call print_text
    jmp .s1
.draw_s0_sel:
    mov si, msg_sys_1_sel
    call print_text

.s1:
    ; Пункт 1: Персонализация
    mov dx, 0x0605
    mov si, msg_sys_2
    cmp byte [sys_selected], 1
    je .draw_s1_sel
    call print_text
    jmp .s2
.draw_s1_sel:
    mov si, msg_sys_2_sel
    call print_text

.s2:
    ; Пункт 2: Формат времени (Новинка!)
    mov dx, 0x0705
    mov si, msg_sys_3
    cmp byte [sys_selected], 2
    je .draw_s2_sel
    call print_text
    jmp .exit_line
.draw_s2_sel:
    mov si, msg_sys_3_sel
    call print_text

.exit_line:
    mov si, msg_sys_exit
    mov dx, 0x0905
    call print_text

.sys_input:
    mov ah, 0x00
    int 0x16

    cmp ah, 0x48        ; Вверх
    je .move_up
    cmp ah, 0x50        ; Вниз
    je .move_down
    cmp al, 0x0D        ; Enter
    je .execute_sys
    cmp ah, 0x01        ; Escape
    je .exit_sys
    jmp .sys_input

.move_up:
    cmp byte [sys_selected], 0
    je .wrap_bottom
    dec byte [sys_selected]
    jmp sys_menu_refresh
.wrap_bottom:
    mov byte [sys_selected], SYS_ITEMS_COUNT - 1
    jmp sys_menu_refresh

.move_down:
    cmp byte [sys_selected], SYS_ITEMS_COUNT - 1
    je .wrap_top
    inc byte [sys_selected]
    jmp sys_menu_refresh
.wrap_top:
    mov byte [sys_selected], 0
    jmp sys_menu_refresh

.execute_sys:
    mov al, [sys_selected]
    cmp al, 0
    je .go_hardware
    cmp al, 1
    je .go_pers
    cmp al, 2
    je .go_time_format
    jmp sys_menu_refresh

.go_hardware:
    call sys_hardware_info
    jmp sysconf_init

.go_pers:
    call sys_personalization
    jmp sysconf_init

.go_time_format:
    call sys_time_format_toggle
    jmp sysconf_init

.exit_sys:
    ret


; =============================================================================
; НАСТРОЙКА ФОРМАТА ВРЕМЕНИ
; =============================================================================
sys_time_format_toggle:
    call clear_to_blue
    call draw_top_bar

    mov si, msg_time_header
    mov dx, 0x0305
    call print_text

    mov si, msg_time_1
    mov dx, 0x0505
    call print_text

    mov si, msg_time_2
    mov dx, 0x0605
    call print_text

.time_input_loop:
    mov ah, 0x00
    int 0x16
    cmp al, '1'
    je .set_24h
    cmp al, '2'
    je .set_12h
    cmp ah, 0x01        ; ESC
    je .time_done
    jmp .time_input_loop

.set_24h:
    mov byte [sys_time_mode], 0     ; 0 = 24-часовой формат
    jmp .time_done

.set_12h:
    mov byte [sys_time_mode], 1     ; 1 = 12-часовой формат (AM/PM)
    jmp .time_done

.time_done:
    ret


; =============================================================================
; 1. ВЫВОД ИНФОРМАЦИИ О ЖЕЛЕЗЕ
; =============================================================================
sys_hardware_info:
    call clear_to_blue
    call draw_top_bar
    mov si, msg_hw_header
    mov dx, 0x0305
    call print_text
    xor eax, eax        
    cpuid               
    mov [cpu_vendor], ebx
    mov [cpu_vendor+4], edx
    mov [cpu_vendor+8], ecx
    mov si, msg_hw_cpu
    mov dx, 0x0505
    call print_text
    mov si, cpu_vendor
    mov dx, 0x0519      
    call print_text
    int 0x12            
    mov bx, 10
    call ax_to_ascii    
    mov si, ascii_buffer
    mov dx, 0x0719
    call print_text
    mov si, msg_kb
    mov dx, 0x0720
    call print_text
    mov si, msg_hw_ram_base
    mov dx, 0x0705
    call print_text
    mov ax, 0xE801
    int 0x15
    jnc .ram_ok
    mov ax, cx
.ram_ok:
    xor dx, dx
    mov bx, 1024
    div bx              
    call ax_to_ascii
    mov si, ascii_buffer
    mov dx, 0x0819
    call print_text
    mov si, msg_mb
    mov dx, 0x0820
    call print_text
    mov si, msg_hw_ram_ext
    mov dx, 0x0805
    call print_text
    mov si, msg_sys_back
    mov dx, 0x0A05
    call print_text
    mov ah, 0x00
    int 0x16
    ret


; =============================================================================
; 2. ПЕРСОНАЛИЗАЦИЯ
; =============================================================================
PERS_ITEMS_COUNT equ 3

sys_personalization:
    mov byte [pers_selected], 0
.pers_refresh:
    call clear_to_blue
    call draw_top_bar
    mov si, msg_cfg_header
    mov dx, 0x0305
    call print_text
.redraw_pers:
    mov dx, 0x0505
    mov si, msg_cfg_1
    cmp byte [pers_selected], 0
    je .draw_c0_sel
    call print_text
    jmp .c1
.draw_c0_sel:
    mov si, msg_cfg_1_sel
    call print_text
.c1:
    mov dx, 0x0605
    mov si, msg_cfg_2
    cmp byte [pers_selected], 1
    je .draw_c1_sel
    call print_text
    jmp .c2
.draw_c1_sel:
    mov si, msg_cfg_2_sel
    call print_text
.c2:
    mov dx, 0x0705
    mov si, msg_cfg_3
    cmp byte [pers_selected], 2
    je .draw_c2_sel
    call print_text
    jmp .pers_exit_line
.draw_c2_sel:
    mov si, msg_cfg_3_sel
    call print_text
.pers_exit_line:
    mov si, msg_sys_back
    mov dx, 0x0905
    call print_text
.pers_input:
    mov ah, 0x00
    int 0x16
    cmp ah, 0x48        
    je .move_up
    cmp ah, 0x50        
    je .move_down
    cmp al, 0x0D        
    je .apply_color
    cmp ah, 0x01        
    je .pers_done
    jmp .pers_input
.move_up:
    cmp byte [pers_selected], 0
    je .wrap_bottom
    dec byte [pers_selected]
    jmp .pers_refresh
.wrap_bottom:
    mov byte [pers_selected], PERS_ITEMS_COUNT - 1
    jmp .pers_refresh
.move_down:
    cmp byte [pers_selected], PERS_ITEMS_COUNT - 1
    je .wrap_top
    inc byte [pers_selected]
    jmp .pers_refresh
.wrap_top:
    mov byte [pers_selected], 0
    jmp .pers_refresh
.apply_color:
    mov al, [pers_selected]
    cmp al, 0
    je .set_blue
    cmp al, 1
    je .set_black
    cmp al, 2
    je .set_grey
    jmp .pers_refresh
.set_blue:
    mov byte [sys_color_attr], 0x17  
    jmp .pers_refresh
.set_black:
    mov byte [sys_color_attr], 0x0A  
    jmp .pers_refresh
.set_grey:
    mov byte [sys_color_attr], 0x70  
    jmp .pers_refresh
.pers_done:
    ret

ax_to_ascii:
    mov di, ascii_buffer + 4 
    mov byte [di], 0         
.loop_div:
    dec di
    xor dx, dx
    mov cx, 10
    div cx                   
    add dl, '0'              
    mov [di], dl
    or ax, ax
    jnz .loop_div
    mov si, di
    ret


; --- СЕГМЕНТ ДАННЫХ SYSCONF ---
sys_color_attr    db 0x17    
sys_time_mode     db 0       ; ГЛОБАЛЬНАЯ НАСТРОЙКА: 0 = 24h, 1 = 12h

sys_selected      db 0
pers_selected     db 0

msg_sys_title     db '--- ARISTOTEL SETUP OPTIONS ---', 0
msg_sys_1         db 'Hardware Info (CPUID & RAM)  ', 0
msg_sys_2         db 'Personalization (Color Theme)', 0
msg_sys_3         db 'System Time Format Utility   ', 0

msg_sys_1_sel     db 'Hardware Info (CPUID & RAM) <<<<<', 0
msg_sys_2_sel     db 'Personalization (Color Theme) <<<<<', 0
msg_sys_3_sel     db 'System Time Format Utility <<<<<', 0

msg_sys_exit      db 'ESC. Return to main menu', 0
msg_sys_back      db 'ESC/Key. Back to previous menu', 0

msg_hw_header     db '=== HARDWARE MONITOR ===', 0
msg_hw_cpu        db 'Processor Vendor: ', 0
msg_hw_ram_base   db 'Base RAM Memory : ', 0
msg_hw_ram_ext    db 'Extended Memory : ', 0
msg_kb            db ' KB', 0
msg_mb            db ' MB', 0

cpu_vendor        times 13 db 0  
ascii_buffer      times 6 db 0   

msg_cfg_header    db '=== SELECT SYSTEM COLOR THEME ===', 0
msg_cfg_1         db 'Standard Blue (Setup Utility)  ', 0
msg_cfg_2         db 'Matrix Black  (Terminal CLI)   ', 0
msg_cfg_3         db 'Classic Grey  (Vintage BIOS)   ', 0

msg_cfg_1_sel     db 'Standard Blue (Setup Utility) <<<<<', 0
msg_cfg_2_sel     db 'Matrix Black  (Terminal CLI) <<<<<', 0
msg_cfg_3_sel     db 'Classic Grey  (Vintage BIOS) <<<<<', 0

msg_time_header   db '=== CONFIG SYSTEM TIME DISPLAY ===', 0
msg_time_1        db 'Press [1] - 24-Hour Format (e.g. 16:30)', 0
msg_time_2        db 'Press [2] - 12-Hour Format (e.g. 04:30 PM)', 0
