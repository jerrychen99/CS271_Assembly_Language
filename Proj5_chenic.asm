TITLE Temperature Statistics     (Proj5_chenic.asm)

; Author: I-Cheng Chen
; Last Modified:
; OSU email address: chenic@oregonstate.edu
; Course number/section:   CS271 Section 401
; Project Number: 5                Due Date: 11/24
; Description: This program generates a series of temperature readings, X per day for Y days
;				(depending on CONSTANTs), and performs some basic statistics on them: daily high and low
;				and average high and low temps. It then prints these results, with descriptive titles.

INCLUDE Irvine32.inc

DAYS_MEASURED = 14
TEMPS_PER_DAY = 11
MIN_TEMP = 20
MAX_TEMP = 80
ARRAYSIZE = 154

.data
intro_1				BYTE	"Welcome to Chaotic Temperature Statistics, by I-Cheng Chen", 13, 10
					BYTE	"This program generates a series of temperature readings, X per day for Y days (depending on CONSTANTS)", 13, 10
					BYTE	", and performs some basic statistics on them: daily high and low", 13, 10
					BYTE	"and average high and low temps. It then prints these results, with descriptive titles.", 0
_result				BYTE	"The temperature readings are as follows (one row is one day):", 0
_result_high		BYTE	"The highest temperature of each day was:", 0
_result_low			BYTE	"The lowest temperature of each day was:", 0
_result_avg_high	BYTE	"The (truncated) average high temperature was: ", 0
_result_avg_low		BYTE	"The (truncated) average low temperature was: ", 0
farewell			BYTE	"Thanks for using Chaotic Temperature Statistics. Goodbye!", 0
tempArray			DWORD	ARRAYSIZE DUP(?)
dailyHighs			DWORD	DAYS_MEASURED DUP(?)
dailyLows			DWORD	DAYS_MEASURED DUP(?)
averageHigh			DWORD	?
averageLow			DWORD	?
everyDay			DWORD	DAYS_MEASURED
everyTemp			DWORD	TEMPS_PER_DAY
one					DWORD   1
_arraySize			DWORD	ARRAYSIZE

.code
main PROC
	CALL	Randomize				; Initialize random number generator

	; print introduction
	PUSH	OFFSET intro_1
	CALL	printGreeting

	; store random temperature to tempArray
	PUSH	_arraySize
	PUSH	OFFSET tempArray
	CALL	generateTemperatures

	; store daily high temperature from tempArray to dailyHighs
	PUSH	OFFSET dailyHighs
	PUSH	OFFSET tempArray
	CALL	findDailyHighs

	; store daily low temperature from tempArray to dailyLows
	PUSH	OFFSET dailyLows
	PUSH	OFFSET tempArray
	CALL	findDailyLows

	; calculate average high and low temperature from dailyHighs and dailyLows, and store into averageHigh and averageLow
	PUSH	OFFSET dailyHighs
	PUSH	OFFSET dailyLows
	PUSH	OFFSET averageHigh
	PUSH	OFFSET averageLow
	CALL	calcAverageLowHighTemps

	; display title and every temperature on everyday
	PUSH	OFFSET tempArray
	PUSH	OFFSET _result
	PUSH	everyDay
	PUSH	everyTemp
	CALL	displayTempArray

	; display title and everyday highest temperature
	PUSH	OFFSET dailyHighs
	PUSH	OFFSET _result_high
	PUSH	one
	PUSH	everyDay
	CALL	displayTempArray

	; display title and everyday lowest temperature
	PUSH	OFFSET dailyLows
	PUSH	OFFSET _result_low
	PUSH	one
	PUSH	everyDay
	CALL	displayTempArray

	; display title and average high temperature
	PUSH	OFFSET _result_avg_high
	PUSH	averageHigh
	CALL	displayTempwithString

	; display title and average low temperature
	PUSH	OFFSET _result_avg_low
	PUSH	averageLow
	CALL	displayTempwithString

	; print farewell information
	CALL	Crlf
	PUSH	OFFSET farewell
	CALL	printGreeting

	Invoke ExitProcess,0					; exit to operating system
main ENDP

printGreeting PROC
	PUSH	EBP
	MOV		EBP, ESP

	;[EBP + 8] = OFFSET intro_1
	;[EBP + 4]	= return address
	;[EPB]		= old EBP

	MOV		EDX, [EBP + 8]					; Load address of message string
	CALL	WriteString
	CALL	Crlf

	POP		EBP
	RET		4
printGreeting ENDP

generateTemperatures PROC
	PUSH	EBP
	MOV		EBP, ESP
	PUSH	ECX
	PUSH	EDI
	PUSH	EAX
	MOV		ECX, [EBP + 12]					; Number of temperatures to generate
	MOV		EDI, [EBP + 8]					; Address of tempArray

arrayLoop:
	MOV		EAX, MAX_TEMP - MIN_TEMP + 1
	CALL	RandomRange						; Generate random value
	ADD		EAX, MIN_TEMP					; Adjust to range [MIN_TEMP, MAX_TEMP]

	MOV		[EDI], EAX						; Store temperature in array
	ADD		EDI, 4							; Move to next element

	LOOP	arrayLoop

	;[EBP + 12] = _arraySize
	;[EBP + 8]  = OFFSET tempArray
	;[EBP + 4]	= return address
	;[EPB]		= old EBP

	POP		EAX
	POP		EDI
	POP		ECX
	POP		EBP
	RET		8
generateTemperatures ENDP

findDailyHighs PROC
	PUSH	EBP
	MOV		EBP, ESP
	PUSH	EDI
	PUSH	ESI
	PUSH	EBX
	PUSH	ECX
	PUSH	EDX
	PUSH	EAX

	MOV		ESI, [EBP + 12]					; Address of dailyHighs array
	MOV		EDI, [EBP + 8]					; Address of tempArray
	MOV		EBX, DAYS_MEASURED

	findMoreHigh:
		MOV		EAX, [EDI]					; First temperature of the day
		ADD		EDI, 4
		MOV		ECX, TEMPS_PER_DAY - 1		; Number of remaining temperatures

	findHigh:
		MOV		EDX, [EDI]
		ADD		EDI, 4
		CMP		EAX, EDX					; check if this is higher temperature
		JGE		skip
		MOV		EAX, EDX					; Update high temperature

	skip:
		LOOP findHigh

	MOV		[ESI], EAX
	ADD		ESI, 4
	DEC		EBX
	JNZ  findMoreHigh

	;[EBP + 12] = OFFSET dailyHigh
	;[EBP + 8]  = OFFSET tempArray
	;[EBP + 4]	= return address
	;[EPB]		= old EBP

	POP		EAX
	POP		EDX
	POP		ECX
	POP		EBX
	POP		ESI
	POP		EDI
	POP		EBP
	RET		8
findDailyHighs ENDP

findDailyLows PROC
	PUSH	EBP
	MOV		EBP, ESP
	PUSH	EDI
	PUSH	ESI
	PUSH	EBX
	PUSH	ECX
	PUSH	EDX
	PUSH	EAX

	MOV		ESI, [EBP + 12]					; Address of dailyLows array
	MOV		EDI, [EBP + 8]					; Address of tempArray
	MOV		EBX, DAYS_MEASURED

	findMoreHigh:
		MOV		EAX, [EDI]
		ADD		EDI, 4
		MOV		ECX, TEMPS_PER_DAY - 1

	findHigh:
		MOV		EDX, [EDI]
		ADD		EDI, 4
		CMP		EAX, EDX
		JL		skip
		MOV		EAX, EDX

	skip:
		LOOP findHigh

	MOV		[ESI], EAX
	ADD		ESI, 4
	DEC		EBX
	JNZ		findMoreHigh

	;[EBP + 12] = OFFSET dailylow
	;[EBP + 8]  = OFFSET tempArray
	;[EBP + 4]	= return address
	;[EPB]		= old EBP

	POP		EAX
	POP		EDX
	POP		ECX
	POP		EBX
	POP		ESI
	POP		EDI
	POP		EBP
	RET		8
findDailyLows ENDP

calcAverageLowHighTemps PROC
	PUSH	EBP
	MOV		EBP, ESP
	PUSH	EDI
	PUSH	ESI
	PUSH	EBX
	PUSH	ECX
	PUSH	EDX

	MOV		EDI, [EBP + 20]					;dailyHigh
	MOV		ESI, [EBP + 12]					;averageHigh
	MOV		EDX, 0					
	MOV		EBX, 0					
	MOV		ECX, DAYS_MEASURED

	countHighAvg:
		MOV		EAX, [EDI]
		ADD		EDI, 4
		ADD		EBX, EAX
		LOOP	countHighAvg

	MOV		EAX, EBX
	MOV		ECX, DAYS_MEASURED
	DIV		ECX
	MOV		[ESI], EAX

	MOV		EBX, 0
	MOV		EDX, 0
	MOV		EDI, [EBP + 16]					;dailyLow
	MOV		ESI, [EBP + 8]					;averageLow

	countLowAvg:
		MOV		EAX, [EDI]
		ADD		EDI, 4
		ADD		EBX, EAX
		LOOP	countLowAvg

	MOV		EAX, EBX
	MOV		ECX, DAYS_MEASURED
	DIV		ECX
	MOV		[ESI], EAX

	;[EBP + 20] = OFFSET dailyHigh
	;[EBP + 16] = OFFSET dailyLow
	;[EBP + 12] = OFFSET averageHigh
	;[EBP + 8]  = OFFSET averageLow
	;[EBP + 4]	= return address
	;[EPB]		= old EBP

	POP		EDX
	POP		ECX
	POP		EBX
	POP		ESI
	POP		EDI
	POP		EBP
	RET		16
calcAverageLowHighTemps ENDP

displayTempArray PROC
	PUSH	EBP
	MOV		EBP, ESP
	PUSH	EAX
	PUSH	EDX
	PUSH	EBX
	PUSH	ECX
	
	MOV		ECX, [EBP + 12]					; day number
	MOV		EDI, [EBP + 20]					; tempArray

	CALL	Crlf
	MOV		EDX, [EBP + 16]					; string message
	CALL	WriteString
	CALL	Crlf

	nextline:
		MOV		EBX, [EBP + 8]				; temperature number

	printTemp:
		MOV		EAX, [EDI]					; current temperature value
		CALL	WriteDec
		ADD		EDI, 4

		MOV		EAX, 32
		CALL	WriteChar					; print ' '

		DEC		EBX
		JNZ		printTemp
		CALL	Crlf
		LOOP	nextline

	;[EBP + 20] = OFFSET tempArray
	;[EBP + 16] = OFFSET _result
	;[EBP + 12] = everyDay
	;[EBP + 8]  = everyTemp
	;[EBP + 4]	= return address
	;[EPB]		= old EBP

	POP		ECX
	POP		EBX
	POP		EDX
	POP		EAX
	POP		EBP
	RET		16
displayTempArray ENDP

displayTempwithString PROC
	PUSH	EBP
	MOV		EBP, ESP
	PUSH	EDX
	PUSH	EAX

	CALL	Crlf

	MOV		EDX, [EBP + 12]					; message offset
	CALL	WriteString

	MOV		EAX, [EBP + 8]					; average temperature
	CALL	WriteDec

	CALL	Crlf
	;[EBP + 12] = OFFSET _result_avg_high
	;[EBP + 8]  = averageHigh
	;[EBP + 4]	= return address
	;[EPB]		= old EBP
	POP		EAX
	POP		EDX
	POP		EBP
	RET		12
displayTempwithString ENDP

END main
