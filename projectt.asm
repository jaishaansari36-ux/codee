INCLUDE Irvine32.inc

.stack 4096

.data

matrixA DWORD 9 DUP(0)
matrixB DWORD 9 DUP(0)
result DWORD 9 DUP(0)

scalarVal DWORD 0
matricesReady DWORD 0

rowIndex DWORD 0
colIndex DWORD 0
kIndex DWORD 0
sumVal DWORD 0

rowPtrA DWORD 0
colPtrB DWORD 0
resultPtr DWORD 0
rowDest DWORD 0

inputMatrixID DWORD 0

msgTitle BYTE 13,10,
"========================================",13,10,
"     3x3 MATRIX ARITHMETIC TOOLKIT",13,10,
"========================================",13,10,0

msgMenu BYTE 13,10,
"1. Input Matrices A and B",13,10,
"2. Display Matrices",13,10,
"3. Matrix Addition (A+B)",13,10,
"4. Matrix Subtraction (A-B)",13,10,
"5. Matrix Multiplication (A*B)",13,10,
"6. Scalar Multiplication (A*k)",13,10,
"7. Transpose Matrix A",13,10,
"8. Exit",13,10,
"Enter your choice: ",0

msgA BYTE 13,10,"Enter 9 elements for Matrix A:",13,10,0
msgB BYTE 13,10,"Enter 9 elements for Matrix B:",13,10,0

msgEnteringA BYTE 13,10,"MATRIX A",13,10,13,10,0
msgEnteringB BYTE 13,10,"MATRIX B",13,10,13,10,0

msgStoredA BYTE "A[",0
msgStoredB BYTE "B[",0

msgBracket BYTE ",",0
msgCloseBracket BYTE "] = ",0

msgShowA BYTE 13,10,"Matrix A:",13,10,0
msgShowB BYTE 13,10,"Matrix B:",13,10,0

msgResult BYTE 13,10,"Result Matrix:",13,10,0

msgScalar BYTE 13,10,"Enter scalar value: ",0

msgInvalid BYTE 13,10,"Invalid choice!",13,10,0

msgInput BYTE 13,10,"Please input matrices first!",13,10,0

msgGoodbye BYTE 13,10,
"Thank you for using Matrix Toolkit!",13,10,0

.code

main PROC

mainMenu:

    call Clrscr

    mov edx, OFFSET msgTitle
    call WriteString

    mov edx, OFFSET msgMenu
    call WriteString

    call ReadInt

    cmp eax, 1
    je inputOption

    cmp eax, 2
    je displayOption

    cmp eax, 3
    je additionOption

    cmp eax, 4
    je subtractionOption

    cmp eax, 5
    je multiplicationOption

    cmp eax, 6
    je scalarOption

    cmp eax, 7
    je transposeOption

    cmp eax, 8
    je exitOption

    mov edx, OFFSET msgInvalid
    call WriteString

    call WaitMsg
    jmp mainMenu

inputOption:

    call Clrscr

    mov edx, OFFSET msgA
    call WriteString

    mov esi, OFFSET matrixA
    call InputMatrix

    mov edx, OFFSET msgB
    call WriteString

    mov esi, OFFSET matrixB
    call InputMatrix

    mov matricesReady, 1

    call WaitMsg
    jmp mainMenu

displayOption:

    call CheckInput
    cmp eax, 0
    je mainMenu

    call Clrscr

    mov edx, OFFSET msgShowA
    call WriteString

    mov esi, OFFSET matrixA
    call DisplayMatrix

    mov edx, OFFSET msgShowB
    call WriteString

    mov esi, OFFSET matrixB
    call DisplayMatrix

    call WaitMsg
    jmp mainMenu

additionOption:

    call CheckInput
    cmp eax, 0
    je mainMenu

    call AddMatrices
    call ShowResult

    call WaitMsg
    jmp mainMenu

subtractionOption:

    call CheckInput
    cmp eax, 0
    je mainMenu

    call SubMatrices
    call ShowResult

    call WaitMsg
    jmp mainMenu

multiplicationOption:

    call CheckInput
    cmp eax, 0
    je mainMenu

    call MultiplyMatrices
    call ShowResult

    call WaitMsg
    jmp mainMenu

scalarOption:

    call CheckInput
    cmp eax, 0
    je mainMenu

    call Clrscr

    mov edx, OFFSET msgScalar
    call WriteString

    call ReadInt
    mov scalarVal, eax

    call ScalarMultiply
    call ShowResult

    call WaitMsg
    jmp mainMenu

transposeOption:

    call CheckInput
    cmp eax, 0
    je mainMenu

    call TransposeMatrix
    call ShowResult

    call WaitMsg
    jmp mainMenu

exitOption:

    call Clrscr

    mov edx, OFFSET msgGoodbye
    call WriteString

    exit

main ENDP

CheckInput PROC

    cmp matricesReady, 1
    je inputAvailable

    mov edx, OFFSET msgInput
    call WriteString

    call WaitMsg

    mov eax, 0
    ret

inputAvailable:

    mov eax, 1
    ret

CheckInput ENDP

InputMatrix PROC USES esi ecx ebx edx

    mov ecx, 9
    mov ebx, 0

    cmp esi, OFFSET matrixA
    jne inputMatrixB

    mov inputMatrixID, 1

    mov edx, OFFSET msgEnteringA
    call WriteString

    jmp inputStart

inputMatrixB:

    mov inputMatrixID, 2

    mov edx, OFFSET msgEnteringB
    call WriteString

inputStart:

inputLoop:

    push ecx
    push ebx
    push esi

    cmp inputMatrixID, 1
    jne showStoredB

    mov edx, OFFSET msgStoredA
    call WriteString

    jmp showStoragePosition

showStoredB:

    mov edx, OFFSET msgStoredB
    call WriteString

showStoragePosition:

    mov eax, ebx
    mov edx, 0
    mov ecx, 3
    div ecx

    inc eax
    call WriteDec

    mov edx, OFFSET msgBracket
    call WriteString

    mov eax, ebx
    mov edx, 0
    mov ecx, 3
    div ecx

    mov eax, edx
    inc eax
    call WriteDec

    mov edx, OFFSET msgCloseBracket
    call WriteString

    pop esi
    pop ebx
    pop ecx

    call ReadInt

    mov [esi], eax

    add esi, 4
    inc ebx

    dec ecx
    jz inputDone
    jmp inputLoop

inputDone:

    ret

InputMatrix ENDP

DisplayMatrix PROC USES esi ecx ebx

    mov ecx, 9
    mov ebx, 0

displayLoop:

    mov eax, [esi]

    push ecx
    push ebx
    push esi

    call WriteInt

    mov al, ' '
    call WriteChar

    pop esi
    pop ebx
    pop ecx

    add esi, 4
    inc ebx

    cmp ebx, 3
    jne continueDisplay

    call Crlf
    mov ebx, 0

continueDisplay:

    loop displayLoop

    ret

DisplayMatrix ENDP

AddMatrices PROC USES esi edi ebx ecx

    mov esi, OFFSET matrixA
    mov edi, OFFSET matrixB
    mov ebx, OFFSET result

    mov ecx, 9

addLoop:

    mov eax, [esi]

    add eax, [edi]

    mov [ebx], eax

    add esi, 4
    add edi, 4
    add ebx, 4

    loop addLoop

    ret

AddMatrices ENDP

SubMatrices PROC USES esi edi ebx ecx

    mov esi, OFFSET matrixA
    mov edi, OFFSET matrixB
    mov ebx, OFFSET result

    mov ecx, 9

subLoop:

    mov eax, [esi]

    sub eax, [edi]

    mov [ebx], eax

    add esi, 4
    add edi, 4
    add ebx, 4

    loop subLoop

    ret

SubMatrices ENDP

MultiplySigned PROC USES ebx ecx edx esi

    xor esi, esi

    cmp eax, 0
    jge firstPositive

    neg eax
    xor esi, 1

firstPositive:

    cmp ebx, 0
    jge secondPositive

    neg ebx
    xor esi, 1

secondPositive:

    xor ecx, ecx

    mov edx, ebx

    cmp edx, 0
    je multiplicationDone

repeatAdd:

    add ecx, eax

    dec edx

    jnz repeatAdd

multiplicationDone:

    mov eax, ecx

    cmp esi, 0
    je multiplicationEnd

    neg eax

multiplicationEnd:

    ret

MultiplySigned ENDP

MultiplyMatrices PROC USES eax ebx ecx edx esi edi

    mov rowPtrA, OFFSET matrixA
    mov colPtrB, OFFSET matrixB
    mov resultPtr, OFFSET result

    mov rowIndex, 0

mulRow:

    cmp rowIndex, 3
    jge mulDone

    mov colIndex, 0

mulCol:

    cmp colIndex, 3
    jge nextMulRow

    mov esi, rowPtrA
    mov edi, colPtrB

    mov sumVal, 0
    mov kIndex, 0

mulInner:

    cmp kIndex, 3
    jge storeResult

    mov eax, [esi]

    mov ebx, [edi]

    call MultiplySigned

    add sumVal, eax

    add esi, 4

    add edi, 12

    inc kIndex

    jmp mulInner

storeResult:

    mov eax, sumVal

    mov esi, resultPtr
    mov [esi], eax

    add resultPtr, 4
    add colPtrB, 4

    inc colIndex

    jmp mulCol

nextMulRow:

    add rowPtrA, 12

    mov colPtrB, OFFSET matrixB

    inc rowIndex

    jmp mulRow

mulDone:

    ret

MultiplyMatrices ENDP

ScalarMultiply PROC USES esi edi ecx ebx

    mov esi, OFFSET matrixA
    mov edi, OFFSET result

    mov ecx, 9

scalarLoop:

    mov eax, [esi]

    mov ebx, scalarVal

    call MultiplySigned

    mov [edi], eax

    add esi, 4
    add edi, 4

    loop scalarLoop

    ret

ScalarMultiply ENDP

TransposeMatrix PROC USES eax ebx ecx esi edi

    mov rowPtrA, OFFSET matrixA
    mov rowDest, OFFSET result

    mov rowIndex, 0

transRow:

    cmp rowIndex, 3
    jge transDone

    mov esi, rowPtrA
    mov edi, rowDest

    mov colIndex, 0

transCol:

    cmp colIndex, 3
    jge nextTransRow

    mov eax, [esi]

    mov [edi], eax

    add esi, 4

    add edi, 12

    inc colIndex

    jmp transCol

nextTransRow:

    add rowPtrA, 12
    add rowDest, 4

    inc rowIndex

    jmp transRow

transDone:

    ret

TransposeMatrix ENDP

ShowResult PROC

    call Crlf

    mov edx, OFFSET msgResult
    call WriteString

    mov esi, OFFSET result
    call DisplayMatrix

    ret

ShowResult ENDP

END main