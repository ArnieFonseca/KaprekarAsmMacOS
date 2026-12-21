 
.set NULL,0
.set ONE, 1
.set TEN, 10
.set BUFFER_SIZE, 5
.set STR_END, BUFFER_SIZE - 1 
.set ZERO, 0
.set ZERO_CHAR, 0x30
.set HEX_16, 0x10

_getstrlen:
    stp fp, lr,[sp,#-HEX_16]!       // Prologue
    stp x1, x2,[sp,#-HEX_16]!       // Save registers X1,X2    
    mov x1,x0                       // Move string address to x1
    mov x0,xzr                      // Zero out byte counter
 

 .getstrlen.loop:
    ldrb w2, [x1]                   // Get byte from address
    cmp w2,NULL                     // Check if null terminator
    b.eq .getstrlen.exit            // Then exit loop
    add x0, x0,ONE                  // Increment Counter
    add x1, x1,ONE                  // Increment Address Pointer
    b .getstrlen.loop               // Continue
 
 .getstrlen.exit:
    ldp x1,x2,[sp],#HEX_16          // Restore X1, X2
    ldp fp,lr,[sp],#HEX_16          // Epilogue
    ret                             // Go back to Caller

_intToString: 
   stp fp, lr,[sp,#-HEX_16]!        // Prologue
   sub sp, sp, HEX_16               // Local variables
   str x1, [sp,#ZERO]               // Save buffer address
   
   // Initialize buffer to spaces
   mov w2, #0x2020
   movk w2,#0x2020,lsl #HEX_16
   str w2,[x1]
   strb w2,[x1,#4]

   add x1, x1, #STR_END             // Points to the end
   mov w2, NULL
   strb w2, [x1]                    // Place null at the end
   mov w3, #TEN                     // Divisor

  .intToString_loop:
   cmp w0, ZERO
   b.eq .intToString_exit
   udiv w4, w0, w3                  // Divide by TEN
   msub w5, w4, w3, w0              // Get the remainder
    
   add w5, w5,#0x30                 // Convert to character
   strb w5, [x1, #-ONE]!            // Store the character
   mov w0, w4                       // Get new  int to convert
   b .intToString_loop 

 .intToString_exit:
   mov x0, x1
   add sp, sp, HEX_16               // Local variables
   ldp fp,lr,[sp],HEX_16            // Epilogue
   ret

_stringToInt:
  stp fp, lr,[sp,#-HEX_16]!         // Prologue

   mov x0, xzr                      // Accumulator reset to zeros            

  .stringToInt_loop:
   ldrb w2, [x1]                    // Retrieve a byte from the buffer
   cmp w2, NULL                     // When null
   b.eq .stringToInt_exit           // Go to exit
   mov w3,TEN                       // Set the divisor
   mul w0,w0,w3                     // Multiply accumulator by ten 
   sub w2, w2,#0x30                 // Convert byte to binary
   add w0,w0,w2                     // Add to the accumulator
   add x1,x1,ONE                    // Increment pointer
   b .stringToInt_loop

  .stringToInt_exit:
  ldp fp,lr,[sp],#HEX_16            // Epilogue
  ret 


_sort:
   stp fp, lr,[sp,#-HEX_16]!        // Prologue

   add x3,x1,ONE                    // Set x3 to the next character 

  .sort_loop:  
   ldrb w4, [x1]                    // Get byte from address
   ldrb w5, [x3]                    // Get byte from address
   cmp w5, NULL                     // When null
   b.eq .sort_exit                  // Go to exit
   cmp w4, w5                       // Compare values for w4 w5
   b.lt .sort_lesser                // Less than go to lesser
   b.eq .sort_nextchar              // equals go to next character
   b.gt .sort_greater               // Otherwise go to greater 

  .sort_lesser:
   cmp w2, ASCENDING                // When Ascending sort flag
   b.eq .sort_nextchar              // Go to next character
   b .sort_exch                     // Swap values

  .sort_nextchar:
   add x3,x3,ONE                    // Add 1 to the pointer
   ldrb w5, [x3]                    // Load the byte for that address
   cmp w5, NULL                     // When null
   b.eq .sort_reset_pointers        // Go to reset pointers
   b .sort_loop                     // otherwise go to loop

 .sort_greater:
  cmp w2, DESCENDING                // When Descending sort flag
  b.eq .sort_nextchar               // Go to next character
  b .sort_exch                      // Swap values

 .sort_exch:
  strb w4, [x3]                     // Exchange values position
  strb w5, [x1]                     // in the buffer area
  b .sort_nextchar                  // Go to next character

 .sort_reset_pointers:
  add x1,x1,ONE                     // Increment x1
  add x3,x1,ONE                     // Adjust x3
  b .sort_loop

 .sort_exit:  
   ldp fp,lr,[sp],#HEX_16          // Epilogue
   ret                             // Go back to Caller