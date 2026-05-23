; =============================================================================
; МОДУЛЬ АКСЕССУАРОВ (a.asm) — PAINT И ТАБЛИЦА СИМВОЛОВ
; =============================================================================

ACCESS_ITEMS_COUNT equ 2

accessories_start:
    mov byte [acc_selected], 0

acc_menu_refresh:
    call clear_to_blue
    call draw_top_bar

    mov si, msg_acc_title
    mov dx, 0x0305
    call print_text

.redraw_acc:
    ; Пункт 0: Простой Paint
    mov dx, 0x0505
    mov si, msg_acc_1
    cmp byte [acc_selected], 0
    je .draw_a0_sel
    call print_text
    jmp .a1
.draw_a0_sel:
    mov si, msg_acc_1_sel
    call print_text

.a1:
    ; Пункт 1: Таблица символов
    mov dx, 0x0605
    mov si, msg_acc_2
    cmp byte [acc_selected], 1
    je .draw_a1_sel
    call print_text
    jmp .exit_line
.draw_a1_sel:
    mov si, msg_acc_2_sel
    call print_text

.exit_line:
    mov si, msg_acc_exit
    mov dx, 0x0805
    call print_text

.acc_input:
    mov ah, 0x00
    int 0x16

    cmp ah, 0x48        ; Вверх
    je .move_up
    cmp ah, 0x50        ; Вниз
    je .move_down
    cmp al, 0x0D        ; Enter
    je .execute_acc
    cmp ah, 0x01        ; Escape
    je .exit_acc
    jmp .acc_input

.move_up:
    cmp byte [acc_selected], 0
    je .wrap_bottom
    dec byte [acc_selected]
    jmp acc_menu_refresh
.wrap_bottom:
    mov byte [acc_selected], ACCESS_ITEMS_COUNT - 1
    jmp acc_menu_refresh

.move_down:
    cmp byte [acc_selected], ACCESS_ITEMS_COUNT - 1
    je .wrap_top
    inc byte [acc_selected]
    jmp acc_menu_refresh
.wrap_top:
    mov byte [acc_selected], 0
    jmp acc_menu_refresh

.execute_acc:
    mov al, [acc_selected]
    cmp al, 0
    je .run_paint
    cmp al, 1
    je .run_charmap
    jmp acc_menu_refresh

.run_paint:
    call app_paint
    jmp accessories_start

.run_charmap:
    call app_charmap
    jmp accessories_start

.exit_acc:
    ret


; =============================================================================
; 1. ПРОСТОЙ ГРАФИЧЕСКИЙ PAINT С ВЫБОРОМ ЦВЕТОВ
; Управление: Стрелочки — движение, ENTER — рисовать @, ЦИФРЫ 1-4 — смена цвета, ESC — выход
; =============================================================================
app_paint:
    ; Включаем цветной текстовый режим 80x25 и возвращаем стандартный курсор
    mov ax, 0x0003
    int 0x10
    
    ; Инициализация параметров
    mov byte [paint_x], 40
    mov byte [paint_y], 12
    mov byte [paint_color], 0x0A ; Начинаем со светло-зеленого цвета

    ; Очищаем весь экран в черный цвет для холста
    mov ah, 0x06
    mov al, 0
    mov bh, 0x07
    xor cx, cx
    mov dx, 0x184F
    int 0x10

.paint_loop:
    ; Отрисовываем нижнюю строку состояния с палитрой (Строка 24)
    mov ah, 0x06
    mov al, 1
    mov bh, 0x70        ; Черный на сером
    mov ch, 24
    mov cl, 0
    mov dh, 24
    mov dl, 79
    int 0x10

    mov si, msg_paint_bar
    mov dx, 0x1801      ; Строка 24, колонка 1
    call print_text

    ; Устанавливаем курсор в текущую позицию рисования
    mov dh, [paint_y]
    mov dl, [paint_x]
    mov ah, 0x02
    mov bh, 0x00
    int 0x10

    ; Ждем ввода от пользователя
    mov ah, 0x00
    int 0x16

    cmp ah, 0x01        ; ESC — выход из Paint
    je .exit_paint

    ; Обработка стрелочек
    cmp ah, 0x48        ; ВВЕРХ
    je .move_up
    cmp ah, 0x50        ; ВНИЗ
    je .move_down
    cmp ah, 0x4B        ; ВЛЕВО
    je .move_left
    cmp ah, 0x4D        ; ВПРАВО
    je .move_right

    ; Обработка выбора цветов (Клавиши 1, 2, 3, 4)
    cmp al, '1'
    je .color_green
    cmp al, '2'
    je .color_red
    cmp al, '3'
    je .color_cyan
    cmp al, '4'
    je .color_yellow

    ; Нажатие ПРОБЕЛА или ENTER — ставим пиксель (собачку @)
    cmp al, 0x0D
    je .draw_pixel
    jmp .paint_loop

.move_up:
    cmp byte [paint_y], 0
    je .paint_loop
    dec byte [paint_y]
    jmp .paint_loop

.move_down:
    cmp byte [paint_y], 23      ; Не заходим на строку состояния (24)
    jge .paint_loop
    inc byte [paint_y]
    jmp .paint_loop

.move_left:
    cmp byte [paint_x], 0
    je .paint_loop
    dec byte [paint_x]
    jmp .paint_loop

.move_right:
    cmp byte [paint_x], 79
    je .paint_loop
    inc byte [paint_x]
    jmp .paint_loop

.color_green:
    mov byte [paint_color], 0x0A
    jmp .paint_loop
.color_red:
    mov byte [paint_color], 0x0C
    jmp .paint_loop
.color_cyan:
    mov byte [paint_color], 0x0B
    jmp .paint_loop
.color_yellow:
    mov byte [paint_color], 0x0E
    jmp .paint_loop

.draw_pixel:
    ; Ставим цветной символ '@' в текущую позицию курсора
    mov ah, 0x09
    mov al, '@'
    mov bh, 0x00
    mov bl, [paint_color]       ; Применяем выбранный цвет на черном фоне
    mov cx, 1
    int 0x10
    jmp .paint_loop

.exit_paint:
    call hide_cursor            ; Скрываем курсор обратно
    ret


; =============================================================================
; 2. ТАБЛИЦА СИМВОЛОВ (CHARACTER MAP)
; Выводит сетку всех доступных ASCII и OEM-символов BIOS
; =============================================================================
app_charmap:
    call clear_to_blue
    call draw_top_bar

    mov si, msg_char_header
    mov dx, 0x0205
    call print_text

    mov byte [char_code], 32    ; Начинаем со стандартных печатных символов
    mov byte [char_row], 4
    mov byte [char_col], 5

.matrix_loop:
    ; Устанавливаем курсор
    mov dh, [char_row]
    mov dl, [char_col]
    mov ah, 0x02
    mov bh, 0x00
    int 0x10

    ; Выводим текущий символ на экран
    mov ah, 0x0E
    mov al, [char_code]
    int 0x10

    ; Сдвигаем колонку вправо для следующего знака
    add byte [char_col], 3
    cmp byte [char_col], 75     ; Дошли до правого края таблицы?
    jl .next_char

    ; Перенос на следующую строчку таблицы
    mov byte [char_col], 5
    inc byte [char_row]

.next_char:
    inc byte [char_code]
    cmp byte [char_code], 255   ; Вывели все символы до конца таблицы?
    jne .matrix_loop

    ; Ожидание клавиши выхода
    mov si, msg_char_exit
    mov dx, 0x1605              ; Выводим внизу экрана
    call print_text
    mov ah, 0x00
    int 0x16
    ret


; =============================================================================
; СЕГМЕНТ ДАННЫХ И ПЕРЕМЕННЫХ МОДУЛЯ
; =============================================================================
acc_selected      db 0
paint_x           db 40
paint_y           db 12
paint_color       db 0x0A

char_code         db 32
char_row          db 4
char_col          db 5

msg_acc_title     db '--- ARISTOTEL OS ACCESSORIES ---', 0
msg_acc_1         db 'TUI Color Paint Brush        ', 0
msg_acc_2         db 'System ASCII Character Map   ', 0

msg_acc_1_sel     db 'TUI Color Paint Brush <<<<<', 0
msg_acc_2_sel     db 'System ASCII Character Map <<<<<', 0

msg_acc_exit      db 'ESC. Return to main menu', 0

msg_paint_bar     db 'Paint: [Arrows]=Move [Enter]=Draw @ [1-4]=Colors [ESC]=Exit', 0
msg_char_header   db '=== OEM BIOS CHARACTER MAP ===', 0
msg_char_exit     db 'Press any key to close Character Map...', 0
