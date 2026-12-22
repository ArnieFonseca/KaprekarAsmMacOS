
.set STDOUT,1
.set SYSWRITE,4
.set SYSEXIT,1

.macro exit, rc
    mov x0, \rc                     // exit code 0
    mov x16, #SYSEXIT               // exit system call
    svc #0x80                       // call kernel 
.endm

.macro getaddr, reg, var
    adrp \reg, \var@PAGE            // address of string (page)
    add \reg, \reg, \var@PAGEOFF    // address of string (offset)
.endm

.macro getvalue, reg, var
    adrp \reg, \var@PAGE            // address of value (page)
    ldr \reg, [ \reg, \var@PAGEOFF ]
.endm

.macro write, var
    getaddr x1, \var                // Get String address
    mov x0, x1                      // Pass address to get string length
    bl _getstrlen                   // Get String Length
    mov x2,x0                       // Place the length in X2
    mov x0, #STDOUT                 // fd = stdout
    mov x16, #SYSWRITE              // write system call
    svc #0x80                       // call kernel
.endm

.macro writeLine, var
    write \var
    write crlf
.endm

.macro intToString, buffer, var
    getaddr x1, \buffer             // Get String address
    mov x0, \var
   
    bl _intToString 
.endm

.macro sort buffer, var
    getaddr x1, \buffer             // Get the buffer address
    mov x2, \var                    // Set the flag to ASCENDING/DESCENDING sorting
    bl _sort                        // Call sort function
.endm

.macro stringToInt, buffer 
    getaddr x1, \buffer             // Get the buffer address
    bl _stringToInt                 // Convert ascending/descending sorted value to an integer
.endm  