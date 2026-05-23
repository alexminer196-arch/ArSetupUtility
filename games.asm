; =============================================================================
; МОДУЛЬ ИГР (games.asm) — ВЕРСИЯ С СУЖЕННЫМ СПАВНОМ И ЗВУКОМ ИЗ ПК-ДИНАМИКА
; =============================================================================

GAME_ITEMS_COUNT equ 3

games_start:
    mov byte [game_selected], 0

games_menu_refresh:
    call clear_to_blue
    call draw_top_bar

    mov si, msg_game_title
    mov dx, 0x0305
    call print_text

.redraw_games:
    ; Пункт 0: Угадай число
    mov dx, 0x0505
    mov si, msg_game_1
    cmp byte [game_selected], 0
    je .draw_g0_sel
    call print_text
    jmp .g1
.draw_g0_sel:
    mov si, msg_game_1_sel
    call print_text

.g1:
    ; Пункт 1: Змейка
    mov dx, 0x0605
    mov si, msg_game_2
    cmp byte [game_selected], 1
    je .draw_g1_sel
    call print_text
    jmp .g2
.draw_g1_sel:
    mov si, msg_game_2_sel
    call print_text

.g2:
    ; Пункт 2: Космолет (Шутер)
    mov dx, 0x0705
    mov si, msg_game_3
    cmp byte [game_selected], 2
    je .draw_g2_sel
    call print_text
    jmp .exit_line
.draw_g2_sel:
    mov si, msg_game_3_sel
    call print_text

.exit_line:
    mov si, msg_game_exit
    mov dx, 0x0905
    call print_text

.game_input:
    mov ah, 0x00
    int 0x16

    cmp ah, 0x48        ; Вверх
    je .move_up
    cmp ah, 0x50        ; Вниз
    je .move_down
    cmp al, 0x0D        ; Enter
    je .execute_game
    cmp ah, 0x01        ; Escape
    je .exit_games
    jmp .game_input

.move_up:
    cmp byte [game_selected], 0
    je .wrap_bottom
    dec byte [game_selected]
    jmp games_menu_refresh
.wrap_bottom:
    mov byte [game_selected], GAME_ITEMS_COUNT - 1
    jmp games_menu_refresh

.move_down:
    cmp byte [game_selected], GAME_ITEMS_COUNT - 1
    je .wrap_top
    inc byte [game_selected]
    jmp games_menu_refresh
.wrap_top:
    mov byte [game_selected], 0
    jmp games_menu_refresh

.execute_game:
    mov al, [game_selected]
    cmp al, 0
    je .play_guess
    cmp al, 1
    je .play_snake
    cmp al, 2
    je .play_space
    jmp games_menu_refresh

.play_guess:
    call game_guess_number
    jmp games_start

.play_snake:
    call game_snake
    jmp games_start

.play_space:
    call game_space_shooter
    jmp games_start

.exit_games:
    ret


; =============================================================================
; ИГРА 1: УГАДАЙ ЧИСЛО
; =============================================================================
game_guess_number:
    call clear_to_blue
    mov si, msg_gn_welcome
    mov dx, 0x0205
    call print_text
    mov ah, 0x00
    int 0x1A            
    mov ax, dx
    xor dx, dx
    mov cx, 10          
    div cx              
    add dl, '0'         
    mov [secret_num], dl
.guess_loop:
    mov si, msg_gn_input
    mov dx, 0x0405
    call print_text
    mov ah, 0x00
    int 0x16
    cmp ah, 0x01        
    je .exit_gn
    mov ah, 0x0E
    int 0x10
    cmp al, [secret_num]
    je .win
    jl .too_low
    jg .too_high
.too_low:
    mov si, msg_gn_low
    mov dx, 0x0605
    call print_text
    jmp .guess_loop
.too_high:
    mov si, msg_gn_high
    mov dx, 0x0605
    call print_text
    jmp .guess_loop
.win:
    mov si, msg_gn_win
    mov dx, 0x0805
    call print_text
    mov ah, 0x00
    int 0x16
.exit_gn:
    ret


; =============================================================================
; ИГРА 2: КЛАССИЧЕСКАЯ ЗМЕЙКА
; =============================================================================
game_snake:
    mov byte [snake_x], 40
    mov byte [snake_y], 12
    mov byte [snake_dir], 'd'
    mov byte [snake_score], '0'
    mov byte [apple_x], 20
    mov byte [apple_y], 8
.snake_loop:
    call clear_to_blue
    mov si, msg_snake_score
    mov dx, 0x0102
    call print_text
    mov al, [snake_score]
    mov ah, 0x0E
    int 0x10
    mov dh, [apple_y]
    mov dl, [apple_x]
    mov ah, 0x02
    int 0x10
    mov al, '@'         
    mov ah, 0x0E
    int 0x10
    mov dh, [snake_y]
    mov dl, [snake_x]
    mov ah, 0x02
    int 0x10
    mov al, '*'         
    mov ah, 0x0E
    int 0x10
    mov cx, 0x00
    mov dx, 0xEA60      
    mov ah, 0x86
    int 0x15
    
    mov ah, 0x01
    int 0x16
    jz .move_snake
    mov ah, 0x00
    int 0x16
    cmp ah, 0x01        
    je .exit_snake
    cmp al, 'w'
    je .set_dir
    cmp al, 's'
    je .set_dir
    cmp al, 'a'
    je .set_dir
    cmp al, 'd'
    je .set_dir
    jmp .move_snake
.set_dir:
    mov [snake_dir], al
.move_snake:
    mov al, [snake_dir]
    cmp al, 'w'
    je .move_up
    cmp al, 's'
    je .move_down
    cmp al, 'a'
    je .move_left
    cmp al, 'd'
    je .move_right
    jmp .check_collision
.move_up:
    dec byte [snake_y]
    jmp .check_collision
.move_down:
    inc byte [snake_y]
    jmp .check_collision
.move_left:
    dec byte [snake_x]
    jmp .check_collision
.move_right:
    inc byte [snake_x]
.check_collision:
    cmp byte [snake_x], 0
    jl .game_over
    cmp byte [snake_x], 79
    jg .game_over
    cmp byte [snake_y], 2       
    jl .game_over
    cmp byte [snake_y], 24
    jg .game_over
    mov al, [snake_x]
    cmp al, [apple_x]
    jne .snake_loop
    mov al, [snake_y]
    cmp al, [apple_y]
    jne .snake_loop
    inc byte [snake_score]
    mov ah, 0x00
    int 0x1A
    mov ax, dx
    xor dx, dx
    mov cx, 65
    div cx
    add dl, 5
    mov [apple_x], dl
    mov ah, 0x00
    int 0x1A
    mov ax, dx
    xor dx, dx
    mov cx, 18
    div cx
    add dl, 4
    mov [apple_y], dl
    jmp .snake_loop
.game_over:
    mov si, msg_game_over
    mov dx, 0x0C1F          
    call print_text
    mov ah, 0x00
    int 0x16
.exit_snake:
    ret


; =============================================================================
; ИГРА 3: КОСМИЧЕСКИЙ ШУТЕР (СПАВН В ПРЕДЕЛАХ 7 КЛЕТОК + АППАРАТНЫЙ ЗВУК)
; =============================================================================
game_space_shooter:
    mov byte [ship_x], 40
    mov byte [laser_active], 0
    mov byte [space_score], '0'
    call target_spawn_algorithm  ; Первичный спавн астероида возле корабля

.space_loop:
    call clear_to_blue

    ; Отрисовка счета
    mov si, msg_space_score
    mov dx, 0x0102
    call print_text
    mov al, [space_score]
    mov ah, 0x0E
    int 0x10

    ; 1. УПРАВЛЕНИЕ ЛАЗЕРОМ
    cmp byte [laser_active], 1
    jne .draw_asteroid
    
    sub byte [laser_y], 2       
    cmp byte [laser_y], 2       
    jle .destroy_laser

    mov dh, [laser_y]
    mov dl, [laser_x]
    mov ah, 0x02
    int 0x10
    mov al, '|'                 
    mov ah, 0x0E
    int 0x10
    jmp .check_laser_hit

.destroy_laser:
    mov byte [laser_active], 0

.draw_asteroid:
    ; 2. ДВИЖЕНИЕ И ОТРИСОВКА АСТЕРОИДА
    inc byte [ast_y]            
    cmp byte [ast_y], 24        
    jge .respawn_asteroid

    mov dh, [ast_y]
    mov dl, [ast_x]
    mov ah, 0x02
    int 0x10
    mov al, 'O'                 
    mov ah, 0x0E
    int 0x10
    jmp .check_ship_collision

.respawn_asteroid:
    call target_spawn_algorithm
    jmp .check_ship_collision

.check_laser_hit:
    ; 3. ПРОВЕРКА ПОПАДАНИЯ
    cmp byte [laser_active], 1
    jne .check_ship_collision
    
    mov al, [laser_x]
    cmp al, [ast_x]             
    jne .check_ship_collision
    
    mov al, [laser_y]
    cmp al, [ast_y]
    jg .check_ship_collision    
    
    ; Попадание! Включаем звук взрыва, начисляем очки и респавним цель
    call play_explosion_sound   
    mov byte [laser_active], 0
    inc byte [space_score]
    call target_spawn_algorithm

.check_ship_collision:
    ; 4. КОЛЛИЗИЯ С КОРАБЛЕМ
    cmp byte [ast_y], 23        
    jne .draw_ship
    mov al, [ast_x]
    cmp al, [ship_x]            
    je .space_game_over

.draw_ship:
    ; 5. ОТРИСОВКА КОРАБЛЯ ИГРОКА
    mov dh, 23                  
    mov dl, [ship_x]
    mov ah, 0x02
    int 0x10
    mov al, 'W'                 
    mov ah, 0x0E
    int 0x10

    ; 6. АППАРАТНАЯ ЗАДЕРЖКА ПО ТАЙМЕРУ BIOS
    push ds
    push ax
    push cx
    mov ax, 0x0040
    mov ds, ax
    mov ax, [0x006C]        
    add ax, 2               
.space_wait_loop:
    mov cx, [0x006C]
    cmp cx, ax
    jl .space_wait_loop
    pop cx
    pop ax
    pop ds

    ; 7. ОБРАБОТКА НАЖАТИЙ КЛАВИАТУРЫ
    mov ah, 0x01
    int 0x16
    jz .space_loop              

    mov ah, 0x00
    int 0x16                    

    cmp ah, 0x01                ; ESC
    je .exit_space
    cmp al, 'a'
    je .ship_left
    cmp al, 'd'
    je .ship_right
    cmp al, ' '                 ; Пробел — огонь
    je .ship_fire
    jmp .space_loop

.ship_left:
    cmp byte [ship_x], 10       ; Ограничение, чтобы не выйти за рамки спавна
    jle .space_loop
    dec byte [ship_x]
    jmp .space_loop

.ship_right:
    cmp byte [ship_x], 70
    jge .space_loop
    inc byte [ship_x]
    jmp .space_loop

.ship_fire:
    mov byte [laser_active], 1   
    mov al, [ship_x]
    mov [laser_x], al            
    mov byte [laser_y], 22       
    jmp .space_loop

.space_game_over:
    mov si, msg_game_over
    mov dx, 0x0C1F          
    call print_text
    mov ah, 0x00            
    int 0x16
.exit_space:
    ret

; --- Алгоритм спавна астероида строго в пределах 7 клеток от игрока ---
target_spawn_algorithm:
    mov byte [ast_y], 3         ; Всегда спавним на 3 строчке
    
    ; Получаем псевдорандом от таймера (0-14)
    mov ah, 0x00
    int 0x1A
    mov ax, dx
    xor dx, dx
    mov cx, 15                  ; 15 возможных смещений (-7...0...+7)
    div cx                      ; DL = остаток (0-14)
    
    sub dl, 7                   ; Превращаем диапазон в (-7...+7)
    
    mov al, [ship_x]            ; Берем текущую координату корабля
    add al, dl                  ; Добавляем смещение
    
    ; Защитная проверка границ экрана (на всякий случай)
    cmp al, 2
    jg .check_max
    mov al, 5
.check_max:
    cmp al, 77
    jl .save_coords
    mov al, 72
.save_coords:
    mov [ast_x], al
    ret

; --- Подпрограмма низкоуровневой генерации звука через PC Speaker ---
play_explosion_sound:
    push ax
    push bx
    push cx

    ; Инициализируем системный таймер 8253 (Режим 3, генератор меандра)
    mov al, 0xB6
    out 0x43, al

    ; Задаем частоту тона (низкий басовый звук взрыва)
    ; Частота = 1193180 / 3000 Гц
    mov ax, 0x0180              
    out 0x42, al                ; Младший байт частоты
    mov al, ah
    out 0x42, al                ; Старший байт частоты

    ; Включаем спикер (устанавливаем 0 и 1 биты порта 0x61)
    in al, 0x61
    or al, 0x03
    out 0x61, al

    ; Короткая задержка, пока звук активен
    mov cx, 0x00
    mov dx, 0x3000              ; Примерно ~12 миллисекунд
    mov ah, 0x86
    int 0x15

    ; Выключаем спикер обратно
    in al, 0x61
    and al, 0xFC                ; Сбрасываем два нижних бита
    out 0x61, al

    pop cx
    pop bx
    pop ax
    ret


; =============================================================================
; ДАННЫЕ И СТРОКИ МОДУЛЯ ИГР
; =============================================================================
game_selected      db 0

msg_game_title     db '--- SELECT GAME MODE ---', 0
msg_game_1         db 'Guess The Number (0-9)  ', 0
msg_game_2         db 'Classic Snake Game      ', 0
msg_game_3         db 'Space Asteroid Shooter  ', 0

msg_game_1_sel     db 'Guess The Number (0-9) <<<<<', 0
msg_game_2_sel     db 'Classic Snake Game <<<<<', 0
msg_game_3_sel     db 'Space Asteroid Shooter <<<<<', 0

msg_game_exit      db 'ESC. Return to main menu', 0

msg_gn_welcome     db '=== GUESS THE NUMBER (0-9) ===', 0
msg_gn_input       db 'Enter your guess: ', 0
msg_gn_low         db 'Too LOW! Try again.           ', 0
msg_gn_high        db 'Too HIGH! Try again.          ', 0
msg_gn_win         db 'YOU WIN! Press any key...     ', 0
secret_num         db 0

snake_x            db 40
snake_y            db 12
snake_dir          db 'd'      
apple_x            db 20
apple_y            db 8
snake_score        db '0'

msg_snake_score    db 'SNAKE SCORE: ', 0
msg_game_over      db 'GAME OVER! Press any key.', 0

ship_x             db 40
ast_x              db 30
ast_y              db 3
laser_x            db 0
laser_y            db 0
laser_active       db 0
space_score        db '0'
msg_space_score    db 'SPACE SCORE: ', 0
