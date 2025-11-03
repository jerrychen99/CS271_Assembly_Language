TITLE Project3   (Proj3_chenic.asm)

; Author: I-Cheng Chen
; Last Modified: 2024/10/30
; OSU email address: chenic@oregonstate.edu
; Course number/section:   CS271 Section 400
; Project Number: 3               Due Date: 2024/11/03
; Description: This program is a Temperature Statistics Tool designed to record,
;			   validate, and analyze daily temperature readings provided by the user.

INCLUDE Irvine32.inc

; (insert macro definitions here)

; (insert constant definitions here)
.data
intro		BYTE	"Welcome to the Temperature Tool by I-Cheng Chen", 13, 10, 0
prompt_1	BYTE	"Please enter daily temperature readings, in celsius, in the specified range", 13, 10
			BYTE	"We will display statistics of the input values including the minimum, maximum, and", 13, 10
			BYTE	" average values, and provide a count of Cold (Less than 0), Cool (0-15), Warm (16-30), ", 13, 10
			BYTE	"and Hot (more than 30) days.", 0
prompt_2	BYTE	"What is your name? ", 0
prompt_3	BYTE	"Hello there, ", 0
prompt_4	BYTE	"Please enter temperature readings in the range [-30, 50] Celsius.", 0
unvalid_1	BYTE	"No... too cold! That can't be right! (Invalid Input)", 0
unvalid_2	BYTE	"Yikes! That's way too hot! (Invalid Input)", 0
result_1	BYTE	"Thanks! Let's work some stats:", 0
result_2	BYTE	"The maximum valid temp reading was ",0
result_3	BYTE	"The minimum valid temp reading was ", 0
result_4	BYTE	"The average temp reading was ", 0
result_5	BYTE	"Number of Cold days: ", 0
result_6	BYTE	"Number of Cool days: ", 0
result_7	BYTE	"Number of Warm days: ", 0
result_8	BYTE	"Number of  Hot days: ", 0
temp_info_1	BYTE	"Daily Temperature: ", 0
temp_info_2	BYTE	" degrees Celsius.", 0
farewell_	BYTE	"Farewell, ", 0
ec_1		BYTE	"**EC: Number of temperature readings is user-defined.", 0
ec_repeat	BYTE	"Please input the number of days you want to record: "
user_name	BYTE	33 DUP(0)

;Temperature constants
Min_Temp	EQU		-30
Max_Temp	EQU		50
Is_Cold		EQU		0
Is_Cool		EQU		15
Is_Warm		EQU		30

; (insert variable definitions here)
data_read	DWORD	?
data_higher	DWORD	Min_Temp
data_lower	DWORD	Max_Temp
data_add	DWORD	0
cold_day	DWORD	0
cool_day	DWORD	0
warm_day	DWORD	0
hot_day		DWORD	0
repeat_time	DWORD	?

.code
main PROC
	;show intro and let user input name and repeat time.
	mov		EDX, OFFSET intro
	call	WriteString
	call	CrLf

	mov		EDX, OFFSET ec_1
	call	WriteString
	call	CrLf
	call	CrLf

	mov		EDX, OFFSET	prompt_1
	call	WriteString
	call	CrLf

	mov		EDX, OFFSET	prompt_2
	call	WriteString
	mov		EDX, OFFSET user_name
	mov		ECX, 32
	call	ReadString						;read user name

	mov		EDX, OFFSET ec_repeat
	call	WriteString
	call	ReadDec							;read repeat time
	mov		repeat_time, EAX

	mov		EDX, OFFSET	prompt_3
	call	WriteString
	mov		EDX, OFFSET	user_name			;print user name
	call	WriteString
	call	CrLf
	call	CrLf

	mov		EDX, OFFSET	prompt_4
	call	WriteString
	call	CrLf

	;start loop for repeat_time
	mov		ECX, repeat_time
loop_start:
	mov		EDX, OFFSET temp_info_1
	call	WriteString
	call	ReadInt							;read each temperature
	mov		data_read, EAX
	cmp		data_read, Max_Temp
	jg		print_too_high					;if too hight, print too high
	cmp		data_read, Min_Temp
	jl		print_too_low					;if too low, print too low

	add		data_add, EAX					;add each temperature for average temperature

	cmp		data_read, Is_Cold
	jge		check_cool						;check data is cold, cool, warm, or hot day

	inc		cold_day						;cool_day = cool_day + 1

record_data:
	;Record highest and lowest temperatures
	mov		EBX, data_higher
	cmp		data_read, EBX
	jle		checkMin
	mov		EBX, data_read
	mov		data_higher, EBX				;record highest data

checkMin:
	mov		EBX, data_lower
	cmp		data_read, EBX
	jge		loop_continue
	mov		EBX, data_read
	mov		data_lower, EBX					;record lowest data

loop_continue:
	loop	loop_start						;loop end when ECX = 0

	;Display results
	mov		EDX, OFFSET result_1
	call	WriteString
	call	CrLf

	mov		EDX, OFFSET result_2
	call	WriteString
	mov		EAX, data_higher
	call	WriteInt
	mov		EDX, OFFSET	temp_info_2
	call	WriteString
	call	CrLf

	mov		EDX, OFFSET result_3
	call	WriteString
	mov		EAX, data_lower
	call	WriteInt
	mov		EDX, OFFSET	temp_info_2
	call	WriteString
	call	CrLf

	mov		EDX, OFFSET result_4
	call	WriteString
	mov		EAX, data_add
	mov		ECX, repeat_time
	shr		ECX, 1							;ECX = repeat_time / 2
	add		EAX, ECX						;rounded integer for repeat_time
	mov		EDX, 0
	mov		ECX, repeat_time
	IDIV	ECX								;calculate average temperature
	call	WriteInt
	mov		EDX, OFFSET	temp_info_2
	call	WriteString
	call	CrLf

	mov		EDX, OFFSET	result_5
	call	WriteString
	mov		EAX, cold_day
	call	WriteDec						;print days of cold days
	call	CrLf

	mov		EDX, OFFSET	result_6
	call	WriteString
	mov		EAX, cool_day
	call	WriteDec						;print days of cool days
	call	CrLf

	mov		EDX, OFFSET	result_7
	call	WriteString
	mov		EAX, warm_day
	call	WriteDec						;print days of warm days
	call	CrLf

	mov		EDX, OFFSET	result_8
	call	WriteString
	mov		EAX, hot_day
	call	WriteDec						;print days of hot days
	call	CrLf
	call	CrLf

	mov		EDX, OFFSET farewell_
	call	WriteString
	mov		EDX, OFFSET	user_name
	call	WriteString

	jmp		end_proj

print_too_high:
	mov		EDX, OFFSET unvalid_2
	call	WriteString
	call	CrLf
	jmp		loop_start

print_too_low:
	mov		EDX, OFFSET	unvalid_1
	call	WriteString
	call	CrLf
	jmp		loop_start

check_cool:
	cmp		data_read, Is_Cool
	jle		increment_cool
	cmp		data_read, Is_Warm
	jle		increment_warm
	inc		hot_day							;hot_day = hot_day + 1
	jmp		record_data

increment_cool:
	inc		cool_day						;cool_day = cool_day + 1
	jmp		record_data

increment_warm:
	inc		warm_day						;warm_day = warm_day + 1
	jmp		record_data

end_proj:
	Invoke ExitProcess,0					; exit to operating system
main ENDP
	

; (insert additional procedures here)

END main
