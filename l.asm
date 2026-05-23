; =============================================================================
; МОДУЛЬ ЛОКАЛИЗАЦИИ И ЯЗЫКА (l.asm)
; =============================================================================

LANG_ITEMS_COUNT equ 2

lang_menu_init:
    mov byte [lang_selected], 0

lang_menu_refresh:
    call clear_to_blue
    call draw_top_bar

    ; Проверяем текущий язык для вывода заголовка
    cmp byte [sys_lang], 1
    je .title_ru
    mov si, msg_lang_title_en
    jmp .print_title
.title_ru:
    mov si, msg_lang_title_ru
.print_title:
    mov dx, 0x0305
    call print_text

.redraw_lang:
    ; Пункт 0: English
    mov dx, 0x0505
    mov si, msg_lang_en_str
    cmp byte [lang_selected], 0
    je .draw_l0_sel
    call print_text
    jmp .l1
.draw_l0_sel:
    mov si, msg_lang_en_sel
    call print_text

.l1:
    ; Пункт 1: Russkiy Translit
    mov dx, 0x0605
    mov si, msg_lang_ru_str
    cmp byte [lang_selected], 1
    je .draw_l1_sel
    call print_text
    jmp .exit_line
.draw_l1_sel:
    mov si, msg_lang_ru_sel
    call print_text

.exit_line:
    cmp byte [sys_lang], 1
    je .exit_ru
    mov si, msg_lang_back_en
    jmp .print_exit
.exit_ru:
    mov si, msg_lang_back_ru
.print_exit:
    mov dx, 0x0805
    call print_text

.lang_input:
    mov ah, 0x00
    int 0x16

    cmp ah, 0x48        ; Вверх
    je .move_up
    cmp ah, 0x50        ; Вниз
    je .move_down
    cmp al, 0x0D        ; Enter
    je .execute_lang
    cmp ah, 0x01        ; Escape
    je .exit_lang_menu
    jmp .lang_input

.move_up:
    cmp byte [lang_selected], 0
    je .wrap_bottom
    dec byte [lang_selected]
    jmp lang_menu_refresh
.wrap_bottom:
    mov byte [lang_selected], LANG_ITEMS_COUNT - 1
    jmp lang_menu_refresh

.move_down:
    cmp byte [lang_selected], LANG_ITEMS_COUNT - 1
    je .wrap_top
    inc byte [lang_selected]
    jmp lang_menu_refresh
.wrap_top:
    mov byte [lang_selected], 0
    jmp lang_menu_refresh

.execute_lang:
    mov al, [lang_selected]
    mov [sys_lang], al  ; Мгновенно меняем глобальный флаг (0 или 1)
    jmp lang_menu_refresh

.exit_lang_menu:
    ret


; =============================================================================
; ГЛОБАЛЬНЫЕ СТРОКИ ДЛЯ ВСЕХ МОДУЛЕЙ СИСТЕМЫ (ПЕРЕНЕСЕНЫ СЮДА)
; =============================================================================
sys_lang          db 0  ; ФЛАГ СИСТЕМЫ: 0 = English, 1 = Translit
lang_selected     db 0

; Строки самого меню выбора языка
msg_lang_title_en db '--- LANGUAGE CONFIGURATION ---', 0
msg_lang_title_ru db '--- NASTROIKA YAZIKA ---', 0

msg_lang_en_str   db '  English Language', 0
msg_lang_en_sel   db '  English Language      <<<<<', 0
msg_lang_ru_str   db '  Russkiy Translit', 0
msg_lang_ru_sel   db '  Russkiy Translit      <<<<<', 0

msg_lang_back_en  db 'ESC. Return to previous menu', 0
msg_lang_back_ru  db 'ESC. Vernutsya v predidushie menu', 0

; --- ТРАНСЛИТ-СТРОКИ ДЛЯ ГЛАВНОГО МЕНЮ (ДЛЯ KERNEL.ASM) ---
msg_title_en      db 'ARISTOTEL STUDIOS      SETUP UTILITY   2026 inc. All rights reserved.', 0
msg_title_ru      db 'ARISTOTEL STUDIOS      UTILITA NASTROIKI  2026 inc. Vse prava zasiseny.', 0

msg_login_en      db 'Welcome! Press ENTER to Login...', 0
msg_login_ru      db 'Dobro pozalovat! Nazmite ENTER dlya vhoda...', 0

msg_ld_en         db 'Loading Desktop Workspace', 0
msg_ld_ru         db 'Zagruzka rabocego stola', 0

; Пункты Desktop (Обычные)
msg_m_games_en    db 'Games (3)      ', 0
msg_m_games_ru    db 'Igri (3)       ', 0
msg_m_prog_en     db 'Programs (3)   ', 0
msg_m_prog_ru     db 'Programmi (3)  ', 0
msg_m_acc_en      db 'Accessories (2)', 0
msg_m_acc_ru      db 'Komponenti (2) ', 0
msg_m_sys_en      db 'System settings', 0
msg_m_sys_ru      db 'Nastroiki      ', 0

; Пункты Desktop (Выбранные)
msg_m_games_en_s  db 'Games (3) <<<<<', 0
msg_m_games_ru_s  db 'Igri (3) <<<<<', 0
msg_m_prog_en_s   db 'Programs (3) <<<<<', 0
msg_m_prog_ru_s   db 'Programmi (3) <<<<<', 0
msg_m_acc_en_s    db 'Accessories (2) <<<<<', 0
msg_m_acc_ru_s    db 'Komponenti (2) <<<<<', 0
msg_m_sys_en_s    db 'System settings <<<<<', 0
msg_m_sys_ru_s    db 'Nastroiki <<<<<', 0
