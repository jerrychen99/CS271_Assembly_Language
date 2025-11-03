TITLE Intern Error-Corrector     (Proj6_chenic.asm)

; Author: I-Cheng Chen
; Last Modified: 12/8/2024
; OSU Email address: chenic@oregonstate.edu
; Course number/section: CS271 Section 400
; Project Number: 6
; Due Date: 12/8/2024
; 
; Description: 
; This program reads a ','-delimited ASCII file containing a series of temperature values,
; reverses the order of the temperatures, and outputs the corrected order to the console.
; The input file is specified by the user at runtime, and temperatures may include 
; negative values. The program ensures proper parsing, handling, and display of the data.

INCLUDE Irvine32.inc

; ---------------------------------------------------------------------------------
; Name: mGetString
;
; Description:
; Displays a prompt message, allows the user to input a string, and reads the input.
;
; Preconditions:
; - The target array (stringGet) is of type DWORD.
;
; Parameters:
; - prompt: Address of the prompt string to display.
; - stringGet: Address of the array to store the input string.
; - length: Maximum length of the input string.
; - byteRead: Variable to store the number of bytes read.
;
; Returns:
; - byteRead: Number of characters read from the input (excluding null terminator).
; - stringGet: Updated with the user's input string.
; ---------------------------------------------------------------------------------
mGetString MACRO prompt, stringGet, length, byteRead
    PUSH	EAX
    PUSH	EDX
    PUSH	ECX

    MOV		EDX, prompt
    CALL	WriteString

    MOV		EDX, stringGet
    MOV		ECX, length                     ; Set max input length (80 in this case)
    CALL	ReadString

    MOV		byteRead, EAX                   ; EAX stores the number of characters read

    POP		ECX
    POP		EDX
    POP		EAX
ENDM

; ---------------------------------------------------------------------------------
; Name: mDisplayString
;
; Description:
; Displays a string and moves to a new line after printing.
;
; Parameters:
; - stringPrint: Address of the string to display.
;
; Returns:
; - None.
; ---------------------------------------------------------------------------------
mDisplayString MACRO stringPrint
    PUSH	EDX

    MOV		EDX, stringPrint
    CALL	WriteString
    CALL	Crlf

    POP		EDX
ENDM

; ---------------------------------------------------------------------------------
; Name: mDisplayChar
;
; Description:
; Displays a single character.
;
; Parameters:
; - charA: Character to display (ASCII value).
;
; Returns:
; - None.
; ---------------------------------------------------------------------------------
mDisplayChar MACRO charA
    PUSH	EAX

    MOV		AL, charA
    CALL	WriteChar

    POP		EAX
ENDM

; (insert constant definitions here)
TEMPS_PER_DAY = 24
DELIMITER     = ','

.data
welcome		  BYTE	    "Welcome to the intern error-corrector! I'll read a ','-delimited file storing a series of temperature values. The file", 13, 10
			  BYTE	    "must be ASCII-formatted. I'll then reverse the ordering and provide the corrected temperature ordering as a printout!", 13, 10
              BYTE      "*EC: This program implements a WriteVal procedure to convert integers to strings and display them, rather than using WriteDec/WriteInt.", 13, 10
			  BYTE	    "Enter the name of the file to be read: ", 0
result_Int    BYTE	    "Here's the corrected temperature order! (WriteInt): ", 0
result_Str	  BYTE	    "Here's the corrected temperature order! (WriteChar): ", 0
farewell	  BYTE	    "Hope that helps resolve the issue, goodbye!", 0
wrongname	  BYTE	    "Your file name was wrong! try again!", 0
inputString	  BYTE	    100 DUP(0)
countByte	  DWORD	    100
byte_read	  DWORD	    0
fileBuffer	  DWORD	    TEMPS_PER_DAY DUP(0)
tempArray	  SDWORD	TEMPS_PER_DAY DUP(0)
intToString	  DWORD		100 DUP(0)
fileHandle	  DWORD	    ?

; (insert variable definitions here)

.code
main PROC
start:
	mGetString OFFSET welcome, OFFSET inputString, countByte, byte_read

	MOV		EDX, OFFSET inputString
	CALL	OpenInputFile
	MOV		fileHandle, EAX

	CMP		fileHandle, INVALID_HANDLE_VALUE
	JNE		_rightFileName
    CALL    Crlf
	mDisplayString OFFSET wrongName
    CALL    Crlf
	JMP		start

_rightFileName:
	MOV		EDX, OFFSET fileBuffer
	MOV		ECX, 1024
	CALL	ReadFromFile

	MOV		EAX, fileHandle
	CALL	CloseFile

	PUSH	OFFSET fileBuffer
	PUSH	OFFSET tempArray
	CALL	ParseTempsFromString

	PUSH	OFFSET tempArray
	PUSH	OFFSET intToString
	CALL	WriteVal

    PUSH    OFFSET result_Str
    PUSH    OFFSET intToString
    CALL    WriteIntToStringReverse

    PUSH    OFFSET farewell
    PUSH    OFFSET result_Int
	PUSH	OFFSET tempArray
	CALL	WriteTempsReverse

; (insert executable instructions here)

	Invoke ExitProcess,0	                ; exit to operating system
main ENDP

; ---------------------------------------------------------------------------------
; Name: ParseTempsFromString
;
; Description:
; Parses a comma-separated string of temperatures, converts them into integers,
; and stores them in a specified array.
;
; Preconditions:
; - The input string (fileBuffer) must be null-terminated.
; - The array (tempArray) must have sufficient space to store the parsed integers.
; - Temperatures may include a leading '-' for negative values.
;
; Parameters:
; - [EBP+12]: Address of the input string (fileBuffer).
; - [EBP+8]: Address of the output array (tempArray).
;
; Returns:
; - The parsed integers are stored in the specified array.
; - No values are directly returned in registers.
; ---------------------------------------------------------------------------------
ParseTempsFromString PROC    
    PUSH    EBP
    MOV     EBP, ESP
    PUSH    EDI
    PUSH    ESI
    PUSH    EAX
    PUSH    EBX
    PUSH    ECX
    PUSH    EDX

    ; [EBP + 12] = OFFSET fileBuffer
    ; [EBP + 8] = OFFSET tempArray
    ; [EBP + 4] = return address
    ; [EBP]     = old EBP

    MOV     ESI, [EBP + 12]                 ; fileBuffer
    MOV     EDI, [EBP + 8]                  ; tempArray
    MOV     BL, DELIMITER                   ; ',' delimiter
    MOV     CH, 0                           ; Initialize flag for negative numbers


parseLoop:
    MOV     AL, [ESI]                       ; Load current character
    CMP     AL, BL                          ; Check if delimiter
    JE      skip                            

    CMP     AL, '-'                         ; Check for negative sign
    JE      negative                        
    MOV     CH, 0                           ; Set flag to positive
    JMP     convert

negative:
    MOV     CH, 1                           ; Set flag to negative
    INC     ESI                             
    
convert:
    MOV     AL, [ESI]                      
    SUB     AL, '0'                         ; Convert char to integer
    MOVZX   EAX, AL

nextDigit:
    INC     ESI                             
    MOV     BL, DELIMITER                  
    MOV     DL, [ESI]                       
    CMP     DL, BL                         
    JE      storeResult                     
    CMP     AL, 0                           ; Check for end of string
    JZ      storeResult                     

    SUB     DL, '0'
    MOVZX   EDX, DL
    MOV     EBX, 10                         ; Base for multiplication
    PUSH    EDX
    IMUL    EBX                             ; Multiply EAX by 10
    POP     EDX
    ADD     EAX, EDX                        ; Add current digit
    JMP     nextDigit

skip:
    INC     ESI                             
    MOV     AL, [ESI]                      
    CMP     AL, 0
    JZ      done                            
    JMP     parseLoop

storeResult:
    CMP     CH, 1                           ; Check if the number is negative
    JE      changeToNeg                     
    JMP     storeToArray

changeToNeg:
    NEG     EAX                             ; Negate the value

storeToArray:
    MOV     [EDI], EAX                      ; Store the number in tempArray
    ADD     EDI, 4                          

    MOV     AL, [ESI]                       ; Check if it's the end of the string
    CMP     AL, 0
    JNZ     parseLoop                      

done:
    POP     EDX
    POP     ECX
    POP     EBX
    POP     EAX
    POP     ESI
    POP     EDI
    POP     EBP
    RET     8
ParseTempsFromString ENDP

; ---------------------------------------------------------------------------------
; Name: WriteTempsReverse
;
; Description:
; Writes the temperatures stored in an array to the console in reverse order,
; separated by a delimiter.
;
; Preconditions:
; - The input array (tempArray) contains valid integer values.
; - The number of elements in the array is equal to TEMPS_PER_DAY.
;
; Parameters:
; - [EBP+8]: Address of the input array (tempArray).
;
; Returns:
; - Displays the temperatures in reverse order, separated by the specified delimiter.
; - Outputs additional messages before and after displaying the values.
; ---------------------------------------------------------------------------------
WriteTempsReverse PROC
    PUSH    EBP
    MOV     EBP, ESP
    PUSH    ESI
    PUSH    ECX
    PUSH    EAX

    ; [EBP + 16] = OFFSET farewell
    ; [EBP + 12] = OFFSET result
    ; [EBP + 8] = OFFSET tempArray
    ; [EBP + 4] = return address
    ; [EBP]     = old EBP

    MOV     ESI, [EBP + 8]                  ; tempArray
    MOV     ECX, TEMPS_PER_DAY             

    ; Reverse and display temperatures
    ADD     ESI, (TEMPS_PER_DAY - 1) * 4    ; Move ESI to the last element of tempArray

    CALL    Crlf
    mDisplayString [EBP + 12]

reverseLoop:
    LODSD
    SUB     ESI, 8
    PUSH    EAX
    CALL    WriteInt                       
    mDisplayChar DELIMITER
    POP     EAX
    LOOP    reverseLoop                     ; Continue until all elements are printed

    CALL    Crlf
    CALL    Crlf
    mDisplayString [EBP + 16]

    POP     EAX
    POP     ECX
    POP     ESI
    POP     EBP
    RET     12                   
WriteTempsReverse ENDP

; ---------------------------------------------------------------------------------
; Name: WriteVal
;
; Description:
; Converts integer values in an array to their ASCII string representation
; and stores them in a string buffer for output.
;
; Parameters:
; - [EBP+12]: Address of the input array (tempArray).
; - [EBP+8]: Address of the string buffer (intToString).
;
; Returns:
; - The integer values are converted to their ASCII string representation.
; - The string is stored in the provided buffer (intToString).
; ---------------------------------------------------------------------------------
WriteVal PROC
    PUSH    EBP
    MOV     EBP, ESP
    PUSH    EDI
    PUSH    ESI
    PUSH    EBX

    ; [EBP + 12] = OFFSET tempArray
    ; [EBP + 8] = OFFSET intToString
    ; [EBP + 4] = return address
    ; [EBP]     = old EBP

    MOV     ESI, [EBP + 12]                 ; tempArray
    MOV     EDI, [EBP + 8]                  ; intToString
    MOV     ECX, TEMPS_PER_DAY
start:
    CMP     ECX, 0
    JE      done
    MOV     EBX, 10                         ; Base 10 for conversion
    MOV     EAX, [ESI]

    ; Check if value is negative
    CMP     EAX, 0
    JGE     PosVal
    MOV     EDX, 1                          ; Mark negative
    PUSH    EDX
    NEG     EAX                             ; Make the number positive
    JMP     NextDigit

PosVal:
    MOV     EDX, 0
    PUSH    EDX
    
NextDigit:
    XOR     EDX, EDX          
    DIV     EBX                             ; Divide ESI by 10, quotient in ESI, remainder in EDX
    ADD     DL, '0'                         ; Convert remainder to ASCII
    MOV     [EDI], DL  
    INC     EDI              
    CMP     EAX, 0                          ; Check if more digits need to be processed
    JNZ     NextDigit
    POP     EDX
    CMP     EDX, 1
    JNE     skipNeg
    MOV     BYTE PTR [EDI], '-'
    INC     EDI
skipNeg:
    MOV     BYTE PTR [EDI], DELIMITER
    INC     EDI
    DEC     ECX
    ADD     ESI, 4
    JMP     start

done:
    MOV     BYTE PTR [EDI], 0               ; Null-terminate

    POP     EBX
    POP     ESI
    POP     EDI
    POP     EBP
    RET     8
WriteVal ENDP

; ---------------------------------------------------------------------------------
; Name: WriteIntToStringReverse
;
; Description:
; Converts and displays the integer values stored in an array to a string,
; but in reverse order.
;
; Parameters:
; - [EBP+12]: Address of the result string (result_Str).
; - [EBP+8]: Address of the input array (tempArray).
;
; Returns:
; - The integer values in reverse order are converted to their ASCII string
;   representation and displayed.
; ---------------------------------------------------------------------------------
WriteIntToStringReverse PROC
    PUSH    EBP
    MOV     EBP, ESP
    PUSH    ESI
    PUSH    ECX
    PUSH    EAX

    ; [EBP + 12] = OFFSET result_Str
    ; [EBP + 8] = OFFSET intToString
    ; [EBP + 4] = return address
    ; [EBP]     = old EBP

    MOV     ESI, [EBP + 8]                  ; intToString
    MOV     ECX, 100             

    ; Reverse and display temperatures
    ADD     ESI, ECX                        ; Move ESI to the last element of tempArray
    SUB     ESI, 1

    CALL    Crlf
    mDisplayString [EBP + 12]

reverseLoop:
    LODSB
    SUB     ESI, 2
    PUSH    EAX
    mDisplayChar AL
    POP     EAX
    LOOP    reverseLoop                     ; Continue until all elements are printed

    CALL    Crlf

    POP     EAX
    POP     ECX
    POP     ESI
    POP     EBP
    RET     8                    
WriteIntToStringReverse ENDP

END main