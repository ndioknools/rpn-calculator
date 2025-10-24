;RPN evaluation is actually simpler because you don't need to handle operator precedence. Instead, you process each token as you read it. If it's a number, push it onto the stack. If it's an operator, pop two numbers, apply the operator, and push the result back.

bits 64

global start

section .bss
    inputBuffer resb 100  ; Reserve 100 bytes for input

section .data
    stringFmt db '%s',0
    resultFmt db 'Result: %lld',10,0
    errorFmt db 'Error: invalid format or division by 0',10,0
    greetingFmt db 'This is Reverse Polish Notation calculator app',10,0
    infoFmt db 'enter an expression or enter "q" in order to close the app',10,'supported (integer) operations: +,-,*,/,^,mod(use percent sign)',10,0
    
    
section .text
    global start
    extern gets    
    extern printf
    extern ExitProcess       

start:
    
    lea rcx,[greetingFmt]
    call printf
    lea rcx,[infoFmt]
    call printf
    
    mainProcess:
    
        lea rcx,[inputBuffer]
        call gets
        
        cmp byte[inputBuffer],'q'
        je endMainProcess
        
        
        lea rsi,[inputBuffer]
        xor rax,rax     ;used for digit of a number 
        mov rbx,1       ;signFlag  
        xor r8,r8       ;numberProcessed flag
        cmp r9,1
        je processInput
        xor r9, r9      ;number of values on stack
        processInput:
            movsx rcx,byte[rsi]
            test cl,cl
            jz done
            
            cmp cl, ' '
            je callFinalizeNumber
            
            checkOperator:
                cmp cl,'+'
                je operator
                cmp cl,'-'
                je checkNegative
                cmp cl,'*'
                je operator
                cmp cl,'/'
                je operator
                cmp cl,'^'
                je operator
                cmp cl,'%'
                je operator                
                    
            checkDigit:
                cmp cl,'0'
                jb invalid
                cmp cl,'9'
                ja invalid
                ;process digit
                sub cl,'0'  ;ascii->integer
                imul rax,10 
                add rax,rcx
                mov r8, 1    ;set flag in r8 indicating that a number is being processed
                jmp next    
                
            checkNegative:
                mov cl, byte[rsi+1]
                cmp cl,'0'
                jb operator
                cmp cl,'9'
                ja operator
                ;is a negative
                mov rbx,-1 ;negative sign
                jmp next ;go past '-'    
                    
            
            operator:
                ;call finalizeNumber ;ensure two previous numbers processed
                test r8, r8
                jz skipFinalize  ; If no number is being processed, skip finalizeNumber
                call finalizeNumber
                skipFinalize:
                            
               
                
                mov cl,byte[rsi] ;after checkNegative in CL we would have the next char, so need to return '-' to CL
                
                cmp cl,'+'
                je addition
                
                cmp cl,'-'
                je subtraction

                cmp cl,'*'
                je multiplication
                
                cmp cl,'/'
                je division
                
                cmp cl,'^'
                je power
                
                cmp cl,'%'
                je modulo
                jne invalid
                
                addition:
                    cmp r9,2
                    jb invalid    ;if less than 2 operatands invalid
                    pop rbx
                    pop rax
                    sub r9,2
                    add rax,rbx
                    jmp pushResult
                    
                subtraction:
                    cmp r9,2
                    jb invalid
                    pop rbx
                    pop rax
                    sub r9,2
                    sub rax,rbx
                    jmp pushResult
                    
                multiplication:
                    cmp r9,2
                    jb invalid
                    pop rbx
                    pop rax
                    sub r9,2
                    imul rax,rbx
                    jmp pushResult
                    
                division:
                    cmp r9,2
                    jb invalid
                    pop rbx
                    pop rax
                    sub r9,2
                    test rbx,rbx ;cmp rbx,0
                    jz invalid
                    cqo ;rax->rdx:rax
                    idiv rbx
                    jmp pushResult
                    
                modulo:
                    cmp r9,2
                    jb invalid
                    pop rbx
                    pop rax
                    sub r9,2
                    test rbx,rbx
                    jz invalid
                    cqo             ; sign-extend RAX into RDX:RAX
                    idiv rbx        ; RAX = quotient, RDX = remainder
                    mov rax, rdx    ; Move remainder to RAX for pushing
                    jmp pushResult
                    
                
                power:
                    cmp r9,2
                    jb invalid
                    
                    pop rbx
                    pop rax
                    sub r9,2

                    
                    cmp rax,1            ; 1 ^<any power> = 1
                    je pushResult
                    
                    test rbx,rbx
                    jnz nonZero
                    
                    mov rax,1
                    jmp pushResult       ; <any number> ^0 = 1
                    
                    nonZero:
                        cmp rbx,1
                        je pushResult
                        js invalid
                        mov rcx,rax
                        computePower:
                            cmp rbx,2
                            jb pushResult
                            imul rcx
                            dec rbx
                            jmp computePower 
                        
                pushResult:
                    push rax
                    inc r9
                    xor rax, rax
                    mov rbx, 1
                    xor r8,r8
                    jmp next
             

            callFinalizeNumber:
                call finalizeNumber ;if previos char was a digit the number will be saved, otherwise we jump to next
                jmp next        
            
             
            finalizeNumber:
                test r8,r8    ;r8=0->no previous positive number
                jz finalizeDone
                ;saveNumber:
                imul rax, rbx          ;apply sign
                
                ;call and ret use the top value from the stack as the return address
                ;we need to push the number to the stack s.t. it is before the value ret will pop
                ;in order to return back to normal execution, we need to pop from stack, push the number, pop back
                pop rbx                ;return address for ret in RBX
                push rax               ;save the number
                push rbx               ;return addres is now at the top          
                
                inc r9                 ;increase number counter            
                xor rax, rax           ;reset accumulator
                mov rbx,1              ;reset sign flag
                xor r8,r8              ;reset numberProcessed flag
                finalizeDone:
                    ret
                      
            invalid:
                lea rcx,[errorFmt]
                call printf
                jmp mainProcess
            
            next:
                inc rsi
                jmp processInput
                
                
        done:
            cmp r9,1
            jne invalid             ;if there is not exactly one value left there in an error
            lea rcx,[resultFmt]
            mov rdx, [rsp] ;pop rdx
            call printf
            jmp mainProcess
    
    endMainProcess:
        xor ecx,ecx
        call ExitProcess   
    
