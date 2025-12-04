       #=================================================================
       # Copyright 2025 Georgia Tech.  All rights reserved.
       # The materials provided by the instructor in this course are for
       # the use of the students currently enrolled in the course.
       # Copyrighted course materials may not be further disseminated.
       # This file must not be made publicly available anywhere.
       # =================================================================
       
       # This is a version of P1-2-shell.asm that can be used to generate
       # map testcases for P1-1.c. It generates a map of pixels without
       # changing them.
       #
       # To generate a test case:
       # 1. place a breakpoint on the jalr on line 28.
       # 2. Run the code and when the breakpoint is reached, Dump Memory to Clipboard.
       # 3. Paste this into a new file and save it with the answer as part of the 
       #    file name. Click on the Debug Console to see what the correct answers are.
       # 4. Save a screenshot of the test case with a similar filename.
.data 
Map: .alloc 625 # 4 pixels packed in each word (2500 pixels = 625 words)
       
.text
Entry: 
       addi a0, gp, Map #Point to the map image array
       addi a7, x0, 582 # The ecall 582 to create the assignment
       ecall
       
End: 
       addi a7, x0, 583 # The ecall 583 to check the answer 
       ecall
       addi a0, x0, 0 #Added for debugging purposes - to see if C is returning student results
       jalr ra, ra, 0
       
       
       
       