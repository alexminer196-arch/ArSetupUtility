org 0x0000

bits 16

MENU_ITEMS_COUNT equ 7      ; На десктопе теперь 7 пунктов меню

kernel_start:
    ; Полная настройка сегментов
    mov ax, cs
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    ; --- 1. ОКНО ВХОДА (LOGIN SCREEN) ---
    mov ax, 0x0003          ; Текстовый режим 80x25
    int 0x10
    call hide_cursor        ; Убираем мигающий курсор

    ; Проверяем язык для окна входа
    cmp byte [sys_lang], 1
    je .login_ru
    mov si, msg_login_en
    jmp .print_login
.login_ru:
    mov si, msg_login_ru
.print_login:
    mov dx, 0x0B18          
    call print_text

.wait_enter:
    mov ah, 0x00
    int 0x16                ; Ждем ENTER
    cmp al, 0x0D            
    jne .wait_enter         

    ; --- 2. АНИМАЦИЯ ВХОДА НА СИНЕМ ФОНЕ ---
    call clear_to_blue       

    ; Проверяем язык для надписи загрузки
    cmp byte [sys_lang], 1
    je .load_ru
    mov si, msg_ld_en
    jmp .print_load
.load_ru:
    mov si, msg_ld_ru
.print_load:
    mov dx, 0x0B1B          
    call print_text

    ; Цикл анимации звездочек (выполняется 3 раза)
    mov cx, 3
.anim_loop:
    push cx
    call run_desktop_loader 
    pop cx
    loop .anim_loop

    ; --- 3. ГЛАВНЫЙ ИНТЕРФЕЙС И НАВИГАЦИЯ ---
main_menu_refresh:
    mov ax, 0x0003          
    int 0x10
    call hide_cursor        

    call clear_to_blue       
    call draw_top_bar       

.redraw_menu:
    ; Пункт 0: Игры
    mov dx, 0x0405          
    cmp byte [current_selected], 0
    je .draw_g_sel
    cmp byte [sys_lang], 1
    je .g_ru
    mov si, msg_m_games_en
    jmp .g_print
.g_ru:
    mov si, msg_m_games_ru
    jmp .g_print
.draw_g_sel:
    cmp byte [sys_lang], 1
    je .g_ru_s
    mov si, msg_m_games_en_s
    jmp .g_print
.g_ru_s:
    mov si, msg_m_games_ru_s
.g_print:
    call print_text

.item_1:
    ; Пункт 1: Программы
    mov dx, 0x0505          
    cmp byte [current_selected], 1
    je .draw_p_sel
    cmp byte [sys_lang], 1
    je .p_ru
    mov si, msg_m_prog_en
    jmp .p_print
.p_ru:
    mov si, msg_m_prog_ru
    jmp .p_print
.draw_p_sel:
    cmp byte [sys_lang], 1
    je .p_ru_s
    mov si, msg_m_prog_en_s
    jmp .p_print
.p_ru_s:
    mov si, msg_m_prog_ru_s
.p_print:
    call print_text

.item_2:
    ; Пункт 2: Аксессуары
    mov dx, 0x0605          
    cmp byte [current_selected], 2
    je .draw_a_sel
    cmp byte [sys_lang], 1
    je .a_ru
    mov si, msg_m_acc_en
    jmp .a_print
.a_ru:
    mov si, msg_m_acc_ru
    jmp .a_print
.draw_a_sel:
    cmp byte [sys_lang], 1
    je .a_ru_s
    mov si, msg_m_acc_en_s
    jmp .a_print
.a_ru_s:
    mov si, msg_m_acc_ru_s
.a_print:
    call print_text

.item_3:
    ; Пункт 3: Языковые настройки (Язык вынесен на главный экран!)
    mov dx, 0x0705          
    cmp byte [current_selected], 3
    je .draw_l_sel
    cmp byte [sys_lang], 1
    je .l_ru
    mov si, msg_m_lang_en
    jmp .l_print
.l_ru:
    mov si, msg_m_lang_ru
    jmp .l_print
.draw_l_sel:
    cmp byte [sys_lang], 1
    je .l_ru_s
    mov si, msg_m_lang_en_s
    jmp .l_print
.l_ru_s:
    mov si, msg_m_lang_ru_s
.l_print:
    call print_text

.item_4:
    ; Пункт 4: Настройки системы
    mov dx, 0x0805          
    cmp byte [current_selected], 4
    je .draw_s_sel
    cmp byte [sys_lang], 1
    je .s_ru
    mov si, msg_m_sys_en
    jmp .s_print
.s_ru:
    mov si, msg_m_sys_ru
    jmp .s_print
.draw_s_sel:
    cmp byte [sys_lang], 1
    je .s_ru_s
    mov si, msg_m_sys_en_s
    jmp .s_print
.s_ru_s:
    mov si, msg_m_sys_ru_s
.s_print:
    call print_text

.item_5:
    ; Пункт 5: Reboot
    mov dx, 0x0905          
    cmp byte [current_selected], 5
    je .draw_r_sel
    mov si, msg_menu_reboot
    jmp .r_print
.draw_r_sel:
    mov si, msg_menu_reboot_sel
.r_print:
    call print_text

.item_6:
    ; Пункт 6: Shutdown
    mov dx, 0x0A05          
    cmp byte [current_selected], 6
    je .draw_sd_sel
    mov si, msg_menu_shutdown
    jmp .sd_print
.draw_sd_sel:
    mov si, msg_menu_shutdown_sel
.sd_print:
    call print_text

.menu_input:
    mov ah, 0x00
    int 0x16

    cmp ah, 0x48            ; Стрелка ВВЕРХ
    je .move_up
    cmp ah, 0x50            ; Стрелка ВНИЗ
    je .move_down
    cmp al, 0x0D            ; ENTER
    je .execute_item
    jmp .menu_input

.move_up:
    cmp byte [current_selected], 0
    je .wrap_bottom
    dec byte [current_selected]
    jmp main_menu_refresh
.wrap_bottom:
    mov byte [current_selected], MENU_ITEMS_COUNT - 1
    jmp main_menu_refresh

.move_down:
    cmp byte [current_selected], MENU_ITEMS_COUNT - 1
    je .wrap_top
    inc byte [current_selected]
    jmp main_menu_refresh
.wrap_top:
    mov byte [current_selected], 0
    jmp main_menu_refresh

.execute_item:
    mov al, [current_selected]
    cmp al, 0
    je .go_games
    cmp al, 1
    je .go_programs
    cmp al, 2
    je .go_accessories
    cmp al, 3
    je .go_language_settings
    cmp al, 4
    je .go_sysconf
    cmp al, 5
    je .go_reboot
    cmp al, 6
    je .go_shutdown
    jmp main_menu_refresh

.go_games:
    call games_start        
    jmp main_menu_refresh
.go_programs:
    call prog_init          
    jmp main_menu_refresh
.go_accessories:
    call accessories_start
    jmp main_menu_refresh
.go_language_settings:
    call lang_menu_init     ; Переход в l.asm
    jmp main_menu_refresh
.go_sysconf:
    call sysconf_init       
    jmp main_menu_refresh
.go_reboot:
    mov al, 0xFE
    out 0x64, al
    jmp 0xFFFF:0x0000
.go_shutdown:
    mov ax, 0x5301
    xor bx, bx
    int 0x15
    mov ax, 0x530E
    xor bx, bx
    mov cx, 0x0102
    int 0x15
    mov ax, 0x5307
    mov bx, 0x0001
    mov cx, 0x0003
    int 0x15
    jmp main_menu_refresh


; --- СИСТЕМНЫЕ ФУНКЦИИ ---

run_desktop_loader:
    mov si, msg_clear_dots
    mov dx, 0x0D26          
    call print_text_with_bg
    mov si, msg_dot1
    mov dx, 0x0D26          
    call print_text_with_bg
    call stable_delay
    mov si, msg_dot2
    mov dx, 0x0D26          
    call print_text_with_bg
    call stable_delay
    mov si, msg_dot3
    mov dx, 0x0D26          
    call print_text_with_bg
    call stable_delay
    ret

stable_delay:
    push ds
    push ax
    push cx
    mov ax, 0x0040
    mov ds, ax
    mov ax, [0x006C]        
    add ax, 5               
.wait_loop:
    mov cx, [0x006C]
    cmp cx, ax
    jl .wait_loop
    pop cx
    pop ax
    pop ds
    ret

hide_cursor:
    mov ah, 0x01
    mov ch, 0x20            
    mov cl, 0x00
    int 0x10
    ret

clear_to_blue:
    mov ah, 0x06
    mov al, 0               
    mov bh, [sys_color_attr] 
    xor cx, cx
    mov dx, 0x184F          
    int 0x10
    ret

draw_top_bar:
    mov ah, 0x06
    mov al, 1               
    mov bh, 0x70            
    xor cx, cx
    mov dx, 0x004F          
    int 0x10

    ; Проверяем язык для верхнего хедера
    cmp byte [sys_lang], 1
    je .title_ru
    mov si, msg_title_en
    jmp .print_title
.title_ru:
    mov si, msg_title_ru
.print_title:
    mov dx, 0x0001          
    call print_text

    call draw_clock
    call draw_tui_help
    ret

draw_clock:
    mov ah, 0x02
    int 0x1A                
    jc .no_rtc
    mov al, ch
    call bcd_to_ascii
    mov [clock_buf], ah     
    mov [clock_buf+1], al   
    mov al, cl
    call bcd_to_ascii
    mov [clock_buf+3], ah
    mov [clock_buf+4], al
    mov si, clock_buf
    mov dx, 0x0046          
    call print_text
.no_rtc:
    ret

bcd_to_ascii:
    mov ah, al
    shr ah, 4               
    add ah, '0'
    and al, 0x0F            
    add al, '0'
    ret

draw_tui_help:
    ; Окно навигации справа подстраивается под язык автоматически
    cmp byte [sys_lang], 1
    je .help_ru
    mov si, msg_tui_select_en
    mov dx, 0x0337          
    call print_text
    mov si, msg_tui_confirm_en
    mov dx, 0x0437          
    call print_text
    ret
.help_ru:
    mov si, msg_tui_select_ru
    mov dx, 0x0337          
    call print_text
    mov si, msg_tui_confirm_ru
    mov dx, 0x0437          
    call print_text
    ret

print_text:
    mov ah, 0x02            
    mov bh, 0x00
    int 0x10
.char_loop:
    lodsb
    or al, al
    jz .exit
    mov ah, 0x0E            
    int 0x10
    jmp .char_loop
.exit:
    ret

print_text_with_bg:
    mov ah, 0x02
    mov bh, 0x00
    int 0x10
.char_loop2:
    lodsb
    or al, al
    jz .exit2
    mov bl, [sys_color_attr] 
    mov bh, 0x00
    mov cx, 1
    mov ah, 0x09            
    int 0x10
    mov ah, 0x0E            
    int 0x10
    jmp .char_loop2
.exit2:
    ret


; =============================================================================
; СЕГМЕНТ ДАННЫХ И СТАТИЧНЫХ СТРОК СИСТЕМЫ
; =============================================================================
current_selected db 0       

; Строки боковой TUI-панели подсказок
msg_tui_select_en    db 24, 25, ' Select item', 0
msg_tui_select_ru    db 24, 25, ' Vrat punkt ', 0
msg_tui_confirm_en   db '[Enter] Confirm', 0
msg_tui_confirm_ru   db '[Enter] Podtverdit', 0

; Строки перезагрузки и выключения (одинаковые для обоих языков)
msg_menu_reboot      db 'Reboot         ', 0
msg_menu_reboot_sel  db 'Reboot <<<<<', 0
msg_menu_shutdown    db 'Shutdown       ', 0
msg_menu_shutdown_sel db 'Shutdown <<<<<', 0

; Локальные строки новой вкладки языка для вывода на десктоп
msg_m_lang_en        db 'Language option', 0
msg_m_lang_ru        db 'Yazik sistemi  ', 0
msg_m_lang_en_s      db 'Language option <<<<<', 0
msg_m_lang_ru_s      db 'Yazik sistemi <<<<<', 0

; Динамические заготовки анимации
msg_clear_dots       db '     ', 0
msg_dot1             db '*    ', 0
msg_dot2             db '**   ', 0
msg_dot3             db '***  ', 0
clock_buf            db '00:00', 0

; --- ПОДКЛЮЧЕНИЕ ВСЕХ СУЩЕСТВУЮЩИХ МОДУЛЕЙ ---
%include "games.asm"
%include "prog.asm"
%include "a.asm"
%include "l.asm"        ; Наш новый добавленный инклуд l.asm!
%include "sysconf.asm"

; Выравнивание под 20 секторов диска (10240 байт)
times 10240-($-$$) db 0
