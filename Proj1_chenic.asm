TITLE Project1     (Proj1_chenic.asm)

; Author: I-Cheng Chen
; Last Modified:2024/10/15
; OSU email address: chenic@oregonstate.edu
; Course number/section:   CS271 Section 400
; Project Number:Project 1                 Due Date:2024/10/20
; Description: This program let the user input two numbers (X > Y),
;              performs basic arithmetic operations (addition, subtraction,
;              multiplication, division), and displays the results. The
;              program will repeat unless the user inputs 'q' to quit.
INCLUDE Irvine32.inc

; (insert macro definitions here)

; (insert constant definitions here)

.data
ecinfo_1	BYTE	"**EC: Repeat until the user chooses to quit with an in-program option", 0
ecinfo_2	BYTE	"**EC: Calculate and display the quotient X/Y, printing the quotient and remainder", 0
info_1		BYTE	"		Simple Arithmetic    ", 0
info_2		BYTE	"by I-Cheng Chen", 0
info_3		BYTE	"Enter two numbers X > Y, and I'll work some math magic!", 0
info_4		BYTE	"First number  X = ", 0
info_5		BYTE	"Second number Y = ", 0
info_6		BYTE	"Press 'q' to quit. Otherwise we'll start again:"
quit_info	BYTE	33 DUP(0)
data_x		DWORD	? 
data_y		DWORD	?
symbal_1	BYTE	" + ", 0
symbal_2	BYTE	" - ", 0
symbal_3	BYTE	" = ", 0
symbal_4	BYTE	" * ", 0
symbal_5	BYTE	" / ", 0
symbal_6	BYTE	" ...... ", 0


; (insert variable definitions here)

.code
main PROC
loop_start:
	; ---- Introduction Section ----
	mov		EDX, OFFSET info_1 
	call	WriteString		;print "		Simple Arithmetic    "
	mov		EDX, OFFSET info_2
	call	WriteString		;print "by I-Cheng Chen"
	call	CrLf			;Like hitting "Enter" at the end of a line
	mov		EDX, OFFSET ecinfo_1
	call	WriteString
	call	CrLf
	mov		EDX, OFFSET ecinfo_2
	call	WriteString
	call	CrLf
	call	CrLf

	; ---- User Input Section ----
	mov		EDX, OFFSET info_3
	call	WriteString		;print "Enter two numbers X > Y, and I'll work some math magic!"
	call	CrLf
	mov		EDX, OFFSET info_4
	call	WriteString		;print "First number  X = "
	mov		EDX, OFFSET data_x
	call	ReadDec
	mov		data_x, EAX		;save data to data_x

	mov		EDX, OFFSET info_5
	call	WriteString		;print "Second number  Y = "
	mov		EDX, OFFSET data_y
	call	ReadDec
	mov		data_y, EAX		;save data to data_y
	call	CrLf

	; ---- Calculation Section ----
	; Perform addition
	mov		EAX, data_x
	call	WriteDec		;print data_x value
	mov		EDX, OFFSET symbal_1
	call	WriteString		;print " + "
	mov		EAX, data_y
	call	WriteDec		;print data_y value
	mov		EDX, OFFSET symbal_3
	call	WriteString
	mov		EBX, 0
	add		EBX, data_x		;add data_x value to EBX and save in EBX
	add		EBX, data_y		;add data_y value to EBX and save in EBX
	mov		EAX, EBX
	call	WriteDec		;print add result EAX value
	call	CrLf

	; Perform subtraction
	mov		EAX, data_x
	call	WriteDec
	mov		EDX, OFFSET symbal_2
	call	WriteString		;print " - "
	mov		EAX, data_y
	call	WriteDec
	mov		EDX, OFFSET symbal_3
	call	WriteString
	mov		EBX, data_x
	sub		EBX, data_y		;use EBX to subtract data_y value and save in EBX
	mov		EAX, EBX
	call	WriteDec		;print sub result EAX value
	call	CrLf

	; Perform multiplication
	mov		EAX, data_x
	call	WriteDec
	mov		EDX, OFFSET symbal_4
	call	WriteString		;print " * "
	mov		EAX, data_y
	call	WriteDec
	mov		EDX, OFFSET symbal_3
	call	WriteString
	mov		EAX, data_x		;multipicand EAX = data_x value
	mov		EBX, data_y		;multiplier  EBX = data_y value
	mul		EBX				;product EDX:EAX
	call	WriteDec		;print EAX(32bit) directly
	call	CrLf

	;Quotient Calculation
	mov		EAX, data_x
	call	WriteDec
	mov		EDX, OFFSET symbal_5
	call	WriteString		;print " / "
	mov		EAX, data_y
	call	WriteDec
	mov		EDX, OFFSET symbal_3
	call	WriteString
	mov		EDX, 0
	mov		EAX, data_x
	mov		EBX, data_y
	div		EBX				;perform division
	call	WriteDec		;print quotient (EAX)
	mov		EDX, OFFSET symbal_6
	call	WriteString
	mov		EDX, 0
	mov		EAX, data_x
	mov		EBX, data_y
	div		EBX
	mov		EAX, EDX
	call	WriteDec		;print remainder (EDX)
	call	CrLf

	; ---- Goodbye Section ----
	; Ask if the user wants to quit or start again
	call	CrLf
	mov		EDX, OFFSET info_6
	call	WriteString		;print "Press 'q' to quit. Otherwise we'll start again:"
	mov		EDX, OFFSET quit_info
	mov		ECX, 32
	call	ReadString		;receive input string to quit_info

	mov		AL, quit_info
	cmp		AL, 'q'			;compare AL and 'q'
	je		exit_loop		;if same, jump to exit_loop

	call	ClrScr
	; (insert executable instructions here)
	JMP		loop_start		;if not same, start again

exit_loop:
	Invoke ExitProcess,0	; exit to operating system
main ENDP

; (insert additional procedures here)

END main
