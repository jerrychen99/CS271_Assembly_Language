TITLE Pascal Triangulator     (Proj4_chenic.asm)

; Author: I-Cheng Chen
; Last Modified: 11/17
; OSU email address: chenic@oregonstate.edu
; Course number/section:   CS271 Section 401
; Project Number: 4                 Due Date: 11/17
; Description: This program will print up to 13 rows of Pascal's Triangle

INCLUDE Irvine32.inc

MAXSIZE = 13
MINSIZE = 1

.data

prompt_1		BYTE	"Pascal's Triangulator - Programmed by I-Cheng Chen!", 0
prompt_2		BYTE	"This program will print up to 13 rows of Pascal's Triangle, per your specific action!", 0
prompt_input	BYTE	"Enter total number of rows to print [1...13]: ", 0
end_info		BYTE	"Thank you for using Pascal's Triangulator. Goodbye!", 0
large_info		BYTE	"input was too large! (Invalid Input)", 0
small_info		BYTE	"input was too small! (Invalid Input)", 0
user_input		DWORD	?            
userRows        DWORD   ?            
currentRow      DWORD   ?               
kValue          DWORD   ?
binCoeff        DWORD   ?


.code
main PROC
	CALL	introduction
	CALL	getUserInput
	CALL	printPascalTriangle
	CALL	farewell

	Invoke ExitProcess,0	        ; exit to operating system

main ENDP

printPascalTriangle PROC 
    MOV     EAX, user_input
    MOV     userRows, EAX
	MOV		EBX, 0

RowLoop:
    CMP     EBX, userRows
    JGE     EndProgram              ; Exit loop if all rows are printed

    MOV     currentRow, EBX         ; Update currentRow

    ; Print the current row
    CALL    printPascalRow           
    CALL    CrLf

    ; Increment loop counter
    INC     EBX                      

    JMP     RowLoop                 
EndProgram:
    RET
printPascalTriangle ENDP

nChooseK PROC
    ; Save Registers
    PUSH    EBX
    PUSH    ESI
    PUSH    EDI

    MOV     EAX, currentRow         ; EAX = n
    MOV     EBX, kValue             ; EBX = k

    ; Handle k = 0 or k = n
    CMP     EBX, 0
    JE      _SetOne
    CMP     EBX, EAX
    JE      _SetOne

    ; If k > n, set binCoeff to 0
    CMP     EBX, EAX
    JG      _SetZero

    MOV     ECX, 1                  ; Initialize counter i=1
    MOV     EAX, 1                  ; Initialize binCoeff=1

_CalcLoop:
    CMP     ECX, EBX
    JG      _StoreResult

    MOV     ESI, currentRow        
    SUB     ESI, ECX                
    ADD     ESI, 1                 
    MUL     ESI                     ; EAX = EAX * (n - i +1)

    ; Divide binCoeff by i
    MOV     EDI, ECX               
    XOR     EDX, EDX                ; Clear EDX for DIV
    DIV     EDI                    

    INC     ECX                     ; i++
    JMP     _CalcLoop

_StoreResult:
    MOV     binCoeff, EAX         
    JMP     _EndCalculation

_SetOne:
    MOV     binCoeff, 1             ; binCoeff =1
    JMP     _EndCalculation

_SetZero:
    XOR     EAX, EAX                ; EAX =0
    MOV     binCoeff, EAX           ; binCoeff=0

_EndCalculation:
    ; Restore Registers
    POP     EDI
    POP     ESI
    POP     EBX

    RET
nChooseK ENDP

printPascalRow PROC
    ; Preserve EAX, EDX, ESI, and EDI
    PUSH    EAX                   
    PUSH    EDX                    
    PUSH    ESI                     
    PUSH    EDI                     

    MOV     ESI, 0                  ; Initialize k to 0

RowElementLoop:
    MOV     EBX, currentRow         
    CMP     ESI, EBX
    JG      EndRow                  ; If k > n, end row

    MOV     kValue, ESI             ; k = current element index
    CALL    nChooseK                

    MOV     EAX, binCoeff           
    CALL    WriteDec                

    ; Print Space
    MOV     EAX, 32                 
    CALL    WriteChar               

    INC     ESI                     ; k++
    JMP     RowElementLoop

EndRow:
    ; Restore preserved registers
    POP     EDI                    
    POP     ESI                    
    POP     EDX                    
    POP     EAX                    
    RET
printPascalRow ENDP

getUserInput PROC
_write:
    ;let user input user_input
    MOV     EDX, OFFSET prompt_input
    CALL    WriteString
    CALL    ReadDec
    
    ;check if input value is valid
    CMP     EAX, MAXSIZE
    JA      _tooLarge

    CMP     EAX, MINSIZE
    JL      _tooSmall
 
    ;valid value -> store
    JMP     _store

_tooLarge:
    ;print value is too large
    MOV     EDX, OFFSET large_info
    CALL    WriteString
    CALL    CrLf
    JMP     _write

_tooSmall:
    ;print value is too small
    MOV     EDX, OFFSET small_info
    CALL    WriteString
    CALL    CrLf
    JMP     _write

_store:
    MOV     user_input, EAX
    RET
getUserInput ENDP

introduction PROC
    ;print introduction content
	MOV		EDX, OFFSET prompt_1
	CALL	WriteString
	CALL	Crlf

	MOV		EDX, OFFSET prompt_2
	CALL	WriteString
	CALL	Crlf
	CALL	Crlf
	RET
introduction ENDP

farewell PROC
    ;print farewell content
	CALL	Crlf
	MOV		EDX, OFFSET end_info
	CALL	WriteString
	CALL	Crlf
farewell ENDP

END main
