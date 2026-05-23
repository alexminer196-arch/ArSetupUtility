; =============================================================================
; МОДУЛЬ ПРОГРАММ (prog.asm) — ВЕРСИЯ С ПОЛНОЦЕННЫМ КАЛЬКУЛЯТОРОМ ЧИСЕЛ
; =============================================================================

PROG_ITEMS_COUNT equ 3

prog_init:
    mov byte [prog_selected], 0

prog_menu_refresh:
    call clear_to_blue
    call draw_top_bar

    mov si, msg_prog_title
    mov dx, 0x0305
    call print_text

.redraw_prog_menu:
    mov dx, 0x0505
    mov si, msg_prog_1
    cmp byte [prog_selected], 0
    je .draw_p0_sel
    call print_text
    jmp .p1
.draw_p0_sel:
    mov si, msg_prog_1_sel
    call print_text

.p1:
    mov dx, 0x0605
    mov si, msg_prog_2
    cmp byte [prog_selected], 1
    je .draw_p1_sel
    call print_text
    jmp .p2
.draw_p1_sel:
    mov si, msg_prog_2_sel
    call print_text

.p2:
    mov dx, 0x0705
    mov si, msg_prog_3
    cmp byte [prog_selected], 2
    je .draw_p2_sel
    call print_text
    jmp .exit_line
.draw_p2_sel:
    mov si, msg_prog_3_sel
    call print_text

.exit_line:
    mov si, msg_prog_exit
    mov dx, 0x0905
    call print_text

.prog_input:
    mov ah, 0x00
    int 0x16

    cmp ah, 0x48        ; Вверх
    je .move_up
    cmp ah, 0x50        ; Вниз
    je .move_down
    cmp al, 0x0D        ; Enter
    je .execute_prog
    cmp ah, 0x01        ; Escape
    je .exit_prog
    jmp .prog_input

.move_up:
    cmp byte [prog_selected], 0
    je .wrap_bottom
    dec byte [prog_selected]
    jmp prog_menu_refresh
.wrap_bottom:
    mov byte [prog_selected], PROG_ITEMS_COUNT - 1
    jmp prog_menu_refresh

.move_down:
    cmp byte [prog_selected], PROG_ITEMS_COUNT - 1
    je .wrap_top
    inc byte [prog_selected]
    jmp prog_menu_refresh
.wrap_top:
    mov byte [prog_selected], 0
    jmp prog_menu_refresh

.execute_prog:
    mov al, [prog_selected]
    cmp al, 0
    je .run_notepad
    cmp al, 1
    je .run_calc
    cmp al, 2
    je .run_cmd
    jmp prog_menu_refresh

.run_notepad:
    call app_notepad
    jmp prog_init

.run_calc:
    call app_calc
    jmp prog_init

.run_cmd:
    call app_cmd
    jmp prog_init

.exit_prog:
    ret


; =============================================================================
; 1. ТЕКСТОВЫЙ РЕДАКТОР (NOTEPAD)
; =============================================================================
app_notepad:
    mov ah, 0x06
    mov al, 0
    mov bh, 0xF0        ; Черный текст на белом фоне
    xor cx, cx
    mov dx, 0x184F
    int 0x10
    mov dx, 0x0000
    mov ah, 0x02
    mov bh, 0x00
    int 0x10
.loop:
    mov ah, 0x00
    int 0x16
    cmp ah, 0x01        ; ESC
    je .done
    cmp al, 0x0D        ; Enter
    je .newline
    mov ah, 0x0E
    int 0x10
    jmp .loop
.newline:
    mov ah, 0x0E
    mov al, 0x0D
    int 0x10
    mov al, 0x0A
    int 0x10
    jmp .loop
.done:
    ret


; =============================================================================
; 2. ТУИ-КАЛЬКУЛЯТОР ЧИСТЫХ ЧИСЕЛ (0-65535) С ВЫБОРОМ ДЕЙСТВИЯ
; =============================================================================
app_calc:
    call clear_to_blue
    mov si, msg_calc_welcome
    mov dx, 0x0105
    call print_text

    ; Ввод Числа 1
    mov si, msg_calc_num1
    mov dx, 0x0305
    call print_text
    call input_number
    mov [calc_val1], ax

    ; Ввод Операции (Стрелочками)
    mov byte [calc_op_sel], 0
.op_menu:
    call clear_to_blue
    mov si, msg_calc_welcome
    mov dx, 0x0105
    call print_text
    
    mov si, msg_calc_op_title
    mov dx, 0x0305
    call print_text

    ; Вывод списка операций
    mov dx, 0x0505
    mov si, msg_op_add
    cmp byte [calc_op_sel], 0
    je .draw_o0
    call print_text
    jmp .o1
.draw_o0:
    mov si, msg_op_add_s
    call print_text

.o1:
    mov dx, 0x0605
    mov si, msg_op_sub
    cmp byte [calc_op_sel], 1
    je .draw_o1
    call print_text
    jmp .o2
.draw_o1:
    mov si, msg_op_sub_s
    call print_text

.o2:
    mov dx, 0x0705
    mov si, msg_op_mul
    cmp byte [calc_op_sel], 2
    je .draw_o2
    call print_text
    jmp .o3
.draw_o2:
    mov si, msg_op_mul_s
    call print_text

.o3:
    mov dx, 0x0805
    mov si, msg_op_div
    cmp byte [calc_op_sel], 3
    je .draw_o3
    call print_text
    jmp .op_input
.draw_o3:
    mov si, msg_op_div_s
    call print_text

.op_input:
    mov ah, 0x00
    int 0x16
    cmp ah, 0x48        ; Вверх
    je .op_up
    cmp ah, 0x50        ; Вниз
    je .op_down
    cmp al, 0x0D        ; Enter
    je .op_chosen
    jmp .op_input
.op_up:
    cmp byte [calc_op_sel], 0
    je .op_wrap_b
    dec byte [calc_op_sel]
    jmp .op_menu
.op_wrap_b:
    mov byte [calc_op_sel], 3
    jmp .op_menu
.op_down:
    cmp byte [calc_op_sel], 3
    je .op_wrap_t
    inc byte [calc_op_sel]
    jmp .op_menu
.op_wrap_t:
    mov byte [calc_op_sel], 0
    jmp .op_menu

.op_chosen:
    ; Ввод Числа 2
    call clear_to_blue
    mov si, msg_calc_welcome
    mov dx, 0x0105
    call print_text
    mov si, msg_calc_num2
    mov dx, 0x0305
    call print_text
    call input_number
    mov [calc_val2], ax

    ; Вычисления
    mov ax, [calc_val1]
    mov bx, [calc_val2]
    mov cl, [calc_op_sel]

    cmp cl, 0
    je .do_add
    cmp cl, 1
    je .do_sub
    cmp cl, 2
    je .do_mul
    cmp cl, 3
    je .do_div

.do_add:
    add ax, bx
    jmp .print_result
.do_sub:
    sub ax, bx
    jmp .print_result
.do_mul:
    mul bx
    jmp .print_result
.do_div:
    cmp bx, 0
    je .div_zero
    xor dx, dx
    div bx
    jmp .print_result
.div_zero:
    mov si, msg_calc_div0
    mov dx, 0x0505
    call print_text
    jmp .calc_end

.print_result:
    push ax
    mov si, msg_calc_res
    mov dx, 0x0505
    call print_text
    pop ax
    
    ; Вывод итогового большого числа на экран
    call print_any_number

.calc_end:
    mov si, msg_any_key
    mov dx, 0x0705
    call print_text
    mov ah, 0x00
    int 0x16
    ret

; Подфункция посимвольного ввода многозначного числа (результат возвращает в AX)
input_number:
    xor ax, ax
    mov [calc_temp], ax
.in_loop:
    mov ah, 0x00
    int 0x16
    cmp al, 0x0D        ; Enter - завершение ввода числа
    je .in_done
    cmp al, '0'
    jb .in_loop
    cmp al, '9'
    jg .in_loop

    ; Эхо-вывод цифры на экран
    mov ah, 0x0E
    int 0x10

    ; Математика сборки числа: temp = (temp * 10) + новая_цифра
    push ax
    sub al, '0'
    xor ah, ah
    push ax
    mov ax, [calc_temp]
    mov cx, 10
    mul cx
    pop bx
    add ax, bx
    mov [calc_temp], ax
    pop ax
    jmp .in_loop
.in_done:
    mov ax, [calc_temp]
    ret

; Подфункция вывода AX как десятичного числа любой длины
print_any_number:
    mov di, calc_ascii_buf + 5
    mov byte [di], 0
.div_loop:
    dec di
    xor dx, dx
    mov cx, 10
    div cx
    add dl, '0'
    mov [di], dl
    or ax, ax
    jnz .div_loop
    mov si, di
    call print_cmd_str
    ret


; =============================================================================
; 3. КОМАНДНАЯ СТРОКА (CMD)
; =============================================================================
app_cmd:
    mov ah, 0x06
    mov al, 0
    mov bh, 0x07
    xor cx, cx
    mov dx, 0x184F
    int 0x10
    mov dx, 0x0000
    mov ah, 0x02
    mov bh, 0x00
    int 0x10
    mov si, msg_cmd_welcome
    call print_cmd_str
.prompt:
    call cmd_newline
    mov si, msg_cmd_prompt
    call print_cmd_str
    mov di, cmd_buffer
    mov cx, 0
.read_char:
    mov ah, 0x00
    int 0x16
    cmp al, 0x0D
    je .interpret
    cmp al, 0x08
    je .backspace
    cmp cx, 14
    jge .read_char
    mov [di], al
    inc di
    inc cx
    mov ah, 0x0E
    int 0x10
    jmp .read_char
.backspace:
    cmp cx, 0
    je .read_char
    dec di
    dec cx
    mov ah, 0x0E
    mov al, 0x08
    int 0x10
    mov al, ' '
    int 0x10
    mov al, 0x08
    int 0x10
    jmp .read_char
.interpret:
    mov byte [di], 0
    call cmd_newline
    cmp cx, 0
    je .prompt

    mov si, cmd_buffer
    mov di, cmd_help
    call compare_strings
    jc .show_help

    mov si, cmd_buffer
    mov di, cmd_ver
    call compare_strings
    jc .show_ver

    mov si, cmd_buffer
    mov di, cmd_cls
    call compare_strings
    jc .execute_cls

    mov si, cmd_buffer
    mov di, cmd_exit
    call compare_strings
    jc .exit_cmd

    mov si, cmd_buffer
    mov di, cmd_nt
    call compare_strings
    jc .run_nt_from_cmd

    mov si, cmd_buffer
    mov di, cmd_calc_alias
    call compare_strings
    jc .run_calc_from_cmd

    mov si, cmd_buffer
    mov di, cmd_snake
    call compare_strings
    jc .run_snake_from_cmd

    mov si, cmd_buffer
    mov di, cmd_guess
    call compare_strings
    jc .run_guess_from_cmd

    mov si, cmd_buffer
    mov di, cmd_reboot
    call compare_strings
    jc .execute_reboot

    mov si, cmd_buffer
    mov di, cmd_shutdown
    call compare_strings
    jc .execute_shutdown

    mov si, msg_cmd_err
    call print_cmd_str
    jmp .prompt

.show_help:
    mov si, msg_help_text
    call print_cmd_str
    jmp .prompt
.show_ver:
    mov si, msg_ver_text
    call print_cmd_str
    jmp .prompt
.execute_cls:
    mov ah, 0x06
    mov al, 0
    mov bh, 0x07
    xor cx, cx
    mov dx, 0x184F
    int 0x10
    mov dx, 0x0000
    mov ah, 0x02
    mov bh, 0x00
    int 0x10
    jmp .prompt
.run_nt_from_cmd:
    call app_notepad
    jmp app_cmd
.run_calc_from_cmd:
    call app_calc
    jmp app_cmd
.run_snake_from_cmd:
    call game_snake
    jmp app_cmd
.run_guess_from_cmd:
    call game_guess_number
    jmp app_cmd
.execute_reboot:
    mov al, 0xFE
    out 0x64, al
    jmp 0xFFFF:0x0000
.execute_shutdown:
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
    mov si, msg_shutdown_fail
    call print_cmd_str
    jmp .prompt
.exit_cmd:
    ret

print_cmd_str:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0E
    int 0x10
    jmp print_cmd_str
.done:
    ret

cmd_newline:
    mov ah, 0x0E
    mov al, 0x0D
    int 0x10
    mov al, 0x0A
    int 0x10
    ret

compare_strings:
.loop:
    mov al, [si]
    mov bl, [di]
    cmp al, bl
    jne .not_equal
    cmp al, 0
    je .equal
    inc si
    inc di
    jmp .loop
.not_equal:
    clc
    ret
.equal:
    stc
    ret


; =============================================================================
; СЕГМЕНТ ДАННЫХ МОДУЛЯ ПРОГРАММ
; =============================================================================
prog_selected    db 0
calc_op_sel      db 0
calc_val1        dw 0
calc_val2        dw 0
calc_temp        dw 0

msg_prog_title   db '--- SELECT PROGRAM ---', 0
msg_prog_1       db 'Notepad (Text Editor)   ', 0
msg_prog_2       db 'Calculator (TUI Engine) ', 0
msg_prog_3       db 'Command Prompt (CMD)    ', 0

msg_prog_1_sel   db 'Notepad (Text Editor) <<<<<', 0
msg_prog_2_sel   db 'Calculator (TUI Engine) <<<<<', 0
msg_prog_3_sel   db 'Command Prompt (CMD) <<<<<', 0

msg_prog_exit    db 'ESC. Return to main menu', 0

msg_calc_welcome  db '=== TUI MATH CALCULATOR v2.0 ===', 0
msg_calc_op_title db 'Choose math operation:', 0
msg_calc_num1     db 'Enter First Number (0-65535) and press Enter: ', 0
msg_calc_num2     db 'Enter Second Number (0-65535) and press Enter: ', 0
msg_calc_res      db 'Result: ', 0
msg_calc_div0     db 'Error: Division by Zero!', 0
msg_any_key       db 'Press any key to return...', 0

msg_op_add        db '  [+] Addition', 0
msg_op_sub        db '  [-] Subtraction', 0
msg_op_mul        db '  [*] Multiplication', 0
msg_op_div        db '  [/] Division', 0

msg_op_add_s      db '  [+] Addition <<<<<', 0
msg_op_sub_s      db '  [-] Subtraction <<<<<', 0
msg_op_mul_s      db '  [*] Multiplication <<<<<', 0
msg_op_div_s      db '  [/] Division <<<<<', 0

msg_cmd_welcome   db 'Aristotel OS Console Edition [Version 1.2]', 0x0D, 0x0A, 'Type "help" to view advanced commands.', 0
msg_cmd_prompt    db 'System\>>', 0
msg_cmd_err       db 'Bad command or file name.', 0
msg_shutdown_fail db 'APM Power-Off Unsupported.', 0

msg_help_text     db 'Commands: help, ver, cls, reboot, shutdown, nt, calc, snake, guess, exit', 0
msg_ver_text      db 'Aristotel OS Kernel v0.2. Native 16-bit Assembly Platform.', 0

cmd_help         db 'help', 0
cmd_ver          db 'ver', 0
cmd_cls          db 'cls', 0
cmd_exit         db 'exit', 0
cmd_reboot       db 'reboot', 0
cmd_shutdown     db 'shutdown', 0
cmd_nt           db 'nt', 0
cmd_calc_alias   db 'calc', 0
cmd_snake        db 'snake', 0
cmd_guess        db 'guess', 0

cmd_buffer       times 16 db 0
calc_ascii_buf   times 7 db 0
