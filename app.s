.section __TEXT,__text,regular,pure_instructions

.global _main
.align 2

.set STACK_ALLOC,0x20
.set KC, 6174
.set ASCENDING, 0
.set DESCENDING, 1

.include "app.macros.s"
.include "app.impl.s"

_main:
    stp fp, lr,[sp,#-0x10]!         // Prologue
    sub sp, sp, #STACK_ALLOC        // Local variables
    .set MAIN.LB_VALUE, 0
    .set MAIN.UB_VALUE, 4
    .set MAIN.PV_VALUE, 8
    .set MAIN.INIT_VALUE, 12
    .set MAIN.COUNTER, 16

    getvalue x0, initValue          // Load Initial Value
    str w0, [sp,#MAIN.INIT_VALUE]   // Save it in local variable
    str w0, [sp,#MAIN.PV_VALUE]     // Set Processing value as initial value
    str wzr, [sp,#MAIN.COUNTER]     // Counter variable initialized to zeros

    writeLine appMessage            // Display Application Message
   
    write  initFormat               // Display Init format with its value
    ldr x0,  [sp,#MAIN.INIT_VALUE]  // Get the Initial Value
    intToString strValue, x0        // Convert to string
    writeLine  strValue                 // Display converted value
  
 .main_loop:
    ldr x0,  [sp,#MAIN.PV_VALUE]    // Retrieve the processing value to process LB

    mov w1, KC                      // Load Kaprekar Constant in register
    cmp w0, w1                      // Compare processing value against Kaprekar Constant 
    b.eq .main_exit                 // Go to exit

    ldr w3, [sp,#MAIN.COUNTER]      // Retrieve counter
    add w3,w3,#0x01                 // Increment counter
    str w3, [sp,#MAIN.COUNTER]      // Save the incremented counter

    sort strValue, ASCENDING  
    stringToInt strValue            // Convert sorted ascending value to an integer
    str w0, [sp,#MAIN.LB_VALUE]     // Save the LB integer in local variable  
    write  strValue                 // Display the ascending sorted value

    write  displayFormat1           // Display " - " separator
      
    ldr x0,  [sp,#MAIN.PV_VALUE]    // Retrieve the processing value to process LB

    sort strValue, DESCENDING
    stringToInt strValue            // Convert sorted descending value to an integer
    str w0, [sp,#MAIN.UB_VALUE]     // Save the UB integer in local variable
    write  strValue                 // Display the descending sorted value
  
    ldr w0, [sp,#MAIN.UB_VALUE]     // Retrieve Upper Bound
    ldr w1, [sp,#MAIN.LB_VALUE]     // Retrieve Lower Bound
    sub w0,w0,w1                    // Calculate the next Kaprekar sequence
    str w0, [sp,#MAIN.PV_VALUE]     // Update the processing value  

    write  displayFormat2           // Display " => " separator

    ldr w0, [sp,#MAIN.PV_VALUE]     // Retrieve processing value from memory
    intToString strValue, x0        // Convert processing value  to string
    writeLine  strValue             // Display the processing value

    b .main_loop                    // Go to main loop

 .main_exit:

    write crlf

    write counterFormat
    ldr w0, [sp,#MAIN.COUNTER]      // Retrieve counter to display number of steps
    intToString strValue, x0        // Convert it to string
    writeLine strValue              // Display the number of steps

    add sp, sp, #STACK_ALLOC        // Deallocate local variables
    ldp fp,lr,[sp],#0x10            // Epilogue
    exit 0                          // Go back to OS
   
.section __TEXT,__cstring,cstring_literals
    appMessage:
        .asciz "Kaprekar's Constant Application\n"
    initFormat:
        .asciz "Initial Value: "
    displayFormat1: .asciz " - "
    displayFormat2: .asciz " => "
    counterFormat: .asciz "Number of steps => "
    crlf:
        .asciz "\n" 
    
.section __DATA,__data
    strValue: 
     .space 5
   
   .p2align 2
    initValue:
     .word 8991
    

