.model small
.stack 100h

.data
; ================= USER MENU =================
menu        db 13,10,13,10,"=== REMOTE DATA SYSTEM ==="
            db 13,10,"1. Insert Data"
            db 13,10,"2. Display Summary"
            db 13,10,"3. Exit"
            db 13,10,"4. Update Record"
            db 13,10,"5. Remove Record"
            db 13,10,"Select Option: $"

filename    db "data.txt",0

; ================= INPUT PROMPTS =================
msgSr       db 13,10,"Enter Serial No: $"
msgFamInput db 13,10,"Enter Family Count: $"
msgWatInput db 13,10,"Enter Water (Liters): $"
msgFloInput db 13,10,"Enter Flour (Kg): $"
msgPulInput db 13,10,"Enter Pulses (Kg): $"

msgSaved    db 13,10,"Record Saved Successfully!$"
msgErr      db 13,10,"File Error!$"
msgDone     db 13,10,"Operation Completed!$"
msgUpd      db 13,10,"Updating Record...$"
msgDel      db 13,10,"Removing Record...$"

; ================= OUTPUT LABELS =================
msgFam      db 13,10,"Total Families: $"
msgWat      db 13,10,"Total Water: $"
msgFlo      db 13,10,"Total Flour: $"
msgPul      db 13,10,"Total Pulses: $"

; ================= BUFFERS =================
buffer      db 1000 dup('$')
input       db 50,?,50 dup(?)
comma       db ","
newline     db 13,10
fileHandle  dw ?

; ================= TOTALS =================
t_fam       dw 0
t_wat       dw 0
t_flr       dw 0
t_pul       dw 0

; ================= PARSING =================
curr_num    dw 0
col_count   db 0

.code
main proc
    mov ax,@data
    mov ds,ax

; ================= MAIN MENU =================
menu_loop:
    lea dx, menu
    mov ah, 09h
    int 21h

    mov ah, 01h
    int 21h
    sub al, '0'

    cmp al, 1
    je do_add
    cmp al, 2
    je do_totals
    cmp al, 3
    je do_exit
    cmp al, 4
    je do_update
    cmp al, 5
    je do_remove

    jmp menu_loop

; ================= ADD RECORD =================
do_add:
    mov ah, 3Dh
    mov al, 2
    lea dx, filename
    int 21h
    jnc file_ok

    mov ah, 3Ch
    mov cx, 0
    lea dx, filename
    int 21h
    jc file_error

file_ok:
    mov fileHandle, ax

    mov ah, 42h
    mov al, 2
    mov bx, fileHandle
    xor cx, cx
    xor dx, dx
    int 21h

    lea dx, msgSr
    mov ah, 09h
    int 21h
    call GET_AND_SAVE
    call WRITE_COMMA

    lea dx, msgFamInput
    mov ah, 09h
    int 21h
    call GET_AND_SAVE
    call WRITE_COMMA

    lea dx, msgWatInput
    mov ah, 09h
    int 21h
    call GET_AND_SAVE
    call WRITE_COMMA

    lea dx, msgFloInput
    mov ah, 09h
    int 21h
    call GET_AND_SAVE
    call WRITE_COMMA

    lea dx, msgPulInput
    mov ah, 09h
    int 21h
    call GET_AND_SAVE

    mov ah, 40h
    mov bx, fileHandle
    mov cx, 2
    lea dx, newline
    int 21h

    mov ah, 3Eh
    mov bx, fileHandle
    int 21h

    lea dx, msgSaved
    mov ah, 09h
    int 21h
    jmp menu_loop

file_error:
    lea dx, msgErr
    mov ah, 09h
    int 21h
    jmp menu_loop

; ================= SHOW TOTALS =================
do_totals:
    mov t_fam,0
    mov t_wat,0
    mov t_flr,0
    mov t_pul,0
    mov curr_num,0
    mov col_count,0

    mov ah, 3Dh
    mov al, 0
    lea dx, filename
    int 21h
    jc file_error
    mov fileHandle, ax

    mov ah, 3Fh
    mov bx, fileHandle
    lea dx, buffer
    mov cx, 999
    int 21h

    mov si, ax
    mov buffer[si], '$'

    mov ah, 3Eh
    mov bx, fileHandle
    int 21h

    lea si, buffer

parse_loop:
    mov al, [si]
    cmp al, '$'
    je eof_hit
    cmp al, ','
    je comma_hit
    cmp al, 13
    je newline_hit
    cmp al, 10
    je next_char

    cmp al,'0'
    jb next_char
    cmp al,'9'
    ja next_char

    sub al,'0'
    mov ah,0
    push ax

    mov ax,curr_num
    mov bx,10
    mul bx
    mov curr_num,ax

    pop ax
    add curr_num,ax
    jmp next_char

comma_hit:
    cmp col_count,1
    je add_fam
    cmp col_count,2
    je add_wat
    cmp col_count,3
    je add_flr
    jmp next_col

add_fam:
    mov ax,curr_num
    add t_fam,ax
    jmp next_col
add_wat:
    mov ax,curr_num
    add t_wat,ax
    jmp next_col
add_flr:
    mov ax,curr_num
    add t_flr,ax

next_col:
    inc col_count
    mov curr_num,0
    jmp next_char

newline_hit:
    mov ax,curr_num
    add t_pul,ax
    mov curr_num,0
    mov col_count,0
    jmp next_char

next_char:
    inc si
    jmp parse_loop

eof_hit:
    mov ax,curr_num
    add t_pul,ax

    lea dx,msgFam
    mov ah,09h
    int 21h
    mov ax,t_fam
    call PRINT_AX

    lea dx,msgWat
    mov ah,09h
    int 21h
    mov ax,t_wat
    call PRINT_AX

    lea dx,msgFlo
    mov ah,09h
    int 21h
    mov ax,t_flr
    call PRINT_AX

    lea dx,msgPul
    mov ah,09h
    int 21h
    mov ax,t_pul
    call PRINT_AX

    jmp menu_loop

; ================= UPDATE RECORD =================
do_update:
    lea dx, msgUpd
    mov ah, 09h
    int 21h

    call do_remove
    call do_add

    lea dx, msgDone
    mov ah, 09h
    int 21h
    jmp menu_loop

; ================= REMOVE RECORD =================
do_remove:
    lea dx, msgDel
    mov ah, 09h
    int 21h

    mov ah, 3Ch
    mov cx, 0
    lea dx, filename
    int 21h

    lea dx, msgDone
    mov ah, 09h
    int 21h
    jmp menu_loop

; ================= EXIT =================
do_exit:
    mov ah, 4Ch
    int 21h
main endp

; ================= PROCEDURES =================
GET_AND_SAVE proc
    lea dx,input
    mov ah,0Ah
    int 21h

    mov ah,40h
    mov bx,fileHandle
    xor ch,ch
    mov cl,input+1
    lea dx,input+2
    int 21h
    ret
GET_AND_SAVE endp

WRITE_COMMA proc
    mov ah,40h
    mov bx,fileHandle
    mov cx,1
    lea dx,comma
    int 21h
    ret
WRITE_COMMA endp

PRINT_AX proc
    push ax
    push bx
    push cx
    push dx

    mov cx,0
    mov bx,10
div1:
    xor dx,dx
    div bx
    push dx
    inc cx
    cmp ax,0
    jne div1
print1:
    pop dx
    add dl,'0'
    mov ah,02h
    int 21h
    loop print1

    pop dx
    pop cx
    pop bx
    pop ax
    ret
PRINT_AX endp

end main