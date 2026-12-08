                      PRINT MACRO strg
    LEA DX, strg
    MOV AH, 9
    INT 21H
ENDM

.MODEL SMALL
.STACK 100H

.DATA
; ---------- boxes ----------
b_top    DB 201, 40 DUP(205), 187, 13, 10, '$'
b_bot    DB 200, 40 DUP(205), 188, 13, 10, '$'
b_blank  DB 186, 40 DUP(' '), 186, 13, 10, '$'
b_title  DB 186, '        NUMBER GUESSING GAME', 12 DUP(' '), 186, 13, 10, '$'
b_gtitle DB 186, '          START  GUESSING!', 14 DUP(' '), 186, 13, 10, '$'
b_help   DB 186, '            HOW TO PLAY', 17 DUP(' '), 186, 13, 10, '$'

; ---------- menu ----------
m1 DB 186, '   1. Start Game', 24 DUP(' '), 186, 13, 10, '$'
m2 DB 186, '   2. How To Play', 23 DUP(' '), 186, 13, 10, '$'
m3 DB 186, '   3. Exit', 30 DUP(' '), 186, 13, 10, '$'

; ---------- instructions ----------
i1 DB 186, '   Computer thinks of a number 1 to 9', 3 DUP(' '), 186, 13, 10, '$'
i2 DB 186, '   You get 5 chances to guess it.', 7 DUP(' '), 186, 13, 10, '$'
i3 DB 186, '   Hints: Too High / Too Low.', 11 DUP(' '), 186, 13, 10, '$'
i4 DB 186, '   Fewer attempts = more points!', 8 DUP(' '), 186, 13, 10, '$'

; ---------- messages ----------
nl        DB 13, 10, '$'
gap       DB 13, 10, 13, 10, 13, 10, '$'
p_choice  DB 13, 10, '  Enter your choice (1-3): $'
p_key     DB 13, 10, '  Press any key to continue...$'
s_think   DB 13, 10, '  I am thinking of a number from 1 to 9.', 13, 10, 13, 10, '$'
s_attempt DB '  Attempt $'
s_of      DB ' of 5 - Enter your guess: $'
h_high    DB '  Too High! Try a smaller number.', 13, 10, '$'
h_low     DB '  Too Low! Try a bigger number.', 13, 10, '$'
h_close   DB '  >> But you are very close!', 13, 10, '$'
h_far     DB '  >> And you are still far away.', 13, 10, '$'
thanks    DB 13, 10, '  Thank you for playing! Goodbye.', 13, 10, '$'

; ---------- input validation messages ----------
invalid_menu DB 13, 10, '  Invalid Choice! Enter 1 to 3 only.', 13, 10, '$'
invalid_guess DB 13, 10, '  Invalid Input! Enter number 1 to 9 only.', 13, 10, '$'

; ---------- trophy (win) ----------
t1 DB '          ___________', 13, 10, '$'
t2 DB '         |           |', 13, 10, '$'
t3 DB '         |    WIN    |', 13, 10, '$'
t4 DB '          \         /', 13, 10, '$'
t5 DB '           \_______/', 13, 10, '$'
t6 DB '               |', 13, 10, '$'
t7 DB '             __|__', 13, 10, '$'
t8 DB '            |_____|', 13, 10, '$'
w1 DB '  Congratulations! You guessed it!', 13, 10, '$'
w2 DB '  Attempts used : $'
w3 DB '  Your score    : $'
w4 DB '  High score    : $'

; ---------- game over ----------
l1 DB '        ______________', 13, 10, '$'
l2 DB '       /              \', 13, 10, '$'
l3 DB '      |   GAME  OVER   |', 13, 10, '$'
l4 DB '       \______________/', 13, 10, '$'
l5 DB '  Better luck next time!', 13, 10, '$'
l6 DB '  The secret number was : $'

; ---------- variables ----------
secret   DB 0
guess    DB 0
attempts DB 0
score    DW 0
best     DW 0

.CODE
; =====================================================
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

menu:
    CALL menu_screen          ;1
    MOV AH, 1
    INT 21H

    CMP AL, '1'
    JE start_it

    CMP AL, '2'
    JE show_help

    CMP AL, '3'
    JE quit

    PRINT invalid_menu
    JMP menu

start_it:
    CALL play_game              ;2
    JMP menu

show_help:
    CALL how_to                  ;3
    JMP menu

quit:
    PRINT thanks
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; =====================================================
; MENU SCREEN
menu_screen PROC
    PRINT gap
    PRINT b_top
    PRINT b_title
    PRINT b_blank
    PRINT m1
    PRINT m2
    PRINT m3
    PRINT b_blank
    PRINT b_bot
    PRINT p_choice
    RET                  ;1
menu_screen ENDP

; =====================================================
; HOW TO PLAY SCREEN
how_to PROC
    PRINT gap
    PRINT b_top
    PRINT b_help
    PRINT b_blank
    PRINT i1
    PRINT i2
    PRINT i3
    PRINT i4
    PRINT b_blank
    PRINT b_bot
    CALL pause_key         ;4
    RET                    ;3
how_to ENDP

; =====================================================
; MAIN GAME
play_game PROC
    MOV attempts, 0

    ; random number 1-9 from system clock
    MOV AH, 2CH
    INT 21H
    MOV AL, DL
    MOV AH, 0
    MOV BL, 9
    DIV BL
    INC AH
    MOV secret, AH

    PRINT gap
    PRINT b_top
    PRINT b_gtitle
    PRINT b_bot
    PRINT s_think

guess_loop:
    INC attempts
    PRINT s_attempt
    MOV AL, attempts
    MOV AH, 0
    CALL print_num      ;5
    PRINT s_of

    MOV AH, 1
    INT 21H

    ; ---------- input validation ----------
    CMP AL, '1'
    JB invalid_input

    CMP AL, '9'
    JA invalid_input

    SUB AL, 30H
    MOV guess, AL
    PRINT nl

    MOV AL, guess
    CMP AL, secret
    JNE wrong
    CALL do_win                  ;6
    RET                         

invalid_input:
    DEC attempts
    PRINT invalid_guess
    JMP guess_loop

wrong:
    CMP AL, secret
    JA high_hint
    PRINT h_low
    JMP hint_done
high_hint:
    PRINT h_high
hint_done:
    CALL hint_close             ;7

    CMP attempts, 5
    JAE out_of_chances
    JMP guess_loop

out_of_chances:
    CALL do_lose                 ;8
    RET                          ;2
play_game ENDP

; =====================================================
; "very close" / "far away" hint
hint_close PROC
    MOV AL, guess
    CMP AL, secret
    JB smaller
    SUB AL, secret
    JMP got_diff
smaller:
    MOV AL, secret
    SUB AL, guess
got_diff:
    CMP AL, 2
    JA far_away
    PRINT h_close
    RET                        ;7
far_away:
    PRINT h_far
    RET
hint_close ENDP

; =====================================================
; WIN SCREEN + SCORE
do_win PROC
    MOV AL, 6
    SUB AL, attempts
    MOV BL, 20
    MUL BL
    MOV score, AX
    CMP AX, best
    JBE keep_best
    MOV best, AX
keep_best:
    PRINT gap
    PRINT t1
    PRINT t2
    PRINT t3
    PRINT t4
    PRINT t5
    PRINT t6
    PRINT t7
    PRINT t8
    PRINT nl
    PRINT w1

    PRINT w2
    MOV AL, attempts
    MOV AH, 0
    CALL print_num         
    PRINT nl

    PRINT w3
    MOV AX, score
    CALL print_num
    PRINT nl

    PRINT w4
    MOV AX, best
    CALL print_num
    PRINT nl

    CALL pause_key
    RET                     ;6  
do_win ENDP               

; =====================================================
; GAME OVER SCREEN
do_lose PROC
    PRINT gap
    PRINT l1
    PRINT l2
    PRINT l3
    PRINT l4
    PRINT nl
    PRINT l5
    PRINT l6
    MOV DL, secret
    ADD DL, 30H
    MOV AH, 2
    INT 21H
    PRINT nl
    CALL pause_key
    RET                     ;8
do_lose ENDP

; =====================================================
; SMALL HELPERS
pause_key PROC
    PRINT p_key
    MOV AH, 1
    INT 21H
    RET                     ;4
pause_key ENDP

print_num PROC
    MOV CX, 0
pn_div:
    MOV DX, 0
    MOV BX, 10
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE pn_div
pn_print:
    POP DX
    ADD DL, 30H
    MOV AH, 2
    INT 21H
    LOOP pn_print
    RET                     ;5
print_num ENDP

END MAIN
