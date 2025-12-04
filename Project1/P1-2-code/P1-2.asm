                      #=================================================================
                      # Copyright 2025 Georgia Tech.  All rights reserved.
                      # The materials provided by the instructor in this course are for
                      # the use of the students currently enrolled in the course.
                      # Copyrighted course materials may not be further disseminated.
                      # This file must not be made publicly available anywhere.
                      # =================================================================
                      # 
                      # P1-2
                      # Student Name: Nehal Singhal
                      # Date: 10/8/2025
                      # This program traces a contour.
                      #
                      # Using ecall 582, it loads 2500 8-bit pixels (as 625 words of 4 pixels each) into a
                      # linear array of words.
                      #
                      # The program must find the length of the contour around the white (0xFF) pixels,
                      # as well as the pixel index (0-2499) of the upper-left and lower-right 
                      # bounding box of the white region. All calculations are relative to the
                      # outermost WHITE pixel of the region, NOT the first black pixel outside the
                      # region. In addition, each white boundary pixel must be changed to color 0xAA.
                      #
                      # Required output register usage (for ecall 583):
                      # a1: Total perimeter calculated 
                      # a2: index of the upper left-most pixel of the bounding box (top left corner)
                      # a3: index of the lower right-most pixel of the bounding box (bottom right corner)
                      #
                      # The program result must be placed in a1, a2, and a3 before
                      # ecall 583 is executed so that the solution may be checked for correctness.
                      #
                      #===========================================================================
                      # CHANGE LOG: 
                      # Date    Modification
                      # 10/08   Converted revised 2-pass bounding box and contour detection C code into RISC-V ASM:
                      #          - 1st pass finds bounding box of white pixels
                      #          - 2nd pass detects contour by neighbor check and edge detection
                      #          - Marks contour pixels 0xAA and counts perimeter
                      #          - Outputs results in a1, a2, a3
                      #===========================================================================
                      
.data 
Map: .alloc 625 # 4 pixels packed in each word (2500 pixels = 625 words)
                      
.text
Entry: 
                      addi a0, gp, Map #Point to the map image array
                      addi a7, x0, 582 # The ecall 582 to create the assignment
                      ecall
                      
                      #***************************************************
                      # AN EXAMPLE OF HIGHLIGHTING A PIXEL
                      # This ecall is only used for debugging purposes.  Be sure to
                      # comment out all uses of this ecall before submitting your solution
                      # so that the instructions don't add to your dynamic and static count.
                      addi a1, x0, 648 # to highlight an individual pixel in the map   
                      addi a7, x0, 584 
                      ecall # with this ecall   
                      #***************************************************
                      
                      #YOUR SOLUTION BELOW HERE
                      
                      #STUDENT CALCULATES THE FOLLOWING 3 PARAMETERS
                      # a1: Total perimeter calculated (AND used to highlight individual pixels) 
                      # a2: index of the upper left-most pixel of the bounding box (top left corner)
                      # a3: index of the lower right-most pixel of the bounding box (bottom right corner) 
                      
                      # Initialize bounding box min and max
                      addi s0, x0, 50 # minRow = 50 (start high)
                      addi s1, x0, -1 # maxRow = -1 (start low)
                      addi s2, x0, 50 # minCol = 50
                      addi s3, x0, -1 # maxCol = -1
                      
                      # First pass: find bounding box of white pixels (0xFF)
                      addi t4, x0, 0 # row
FirstPassRowLoop: 
                      addi t0, x0, 50
                      bge t4, t0, SecondPassSetup
                      
                      addi t5, x0, 0 # col
FirstPassColLoop: 
                      addi t0, x0, 50
                      bge t5, t0, FirstPassNextRow
                      
                      # index = row*50 + col
                      addi t0, x0, 50
                      mul t6, t4, t0
                      add t6, t6, t5
                      
                      # word index = index / 4
                      srli t0, t6, 2
                      
                      # byte offset = index % 4
                      andi t1, t6, 3
                      
                      slli t2, t0, 2
                      add t2, a0, t2 # address of word
                      
                      lw t3, 0(t2)
                      
                      # Extract pixel at offset
                      addi t5, x0, 8
                      mul t6, t1, t5
                      srl t0, t3, t6
                      addi t1, x0, 0xFF
                      andi t0, t0, 0xFF
                      
                      # Check if pixel == 0xFF
                      bne t0, t1, FirstPassContinue
                      
                      # Update minRow if row < minRow
                      blt t4, s0, UpdateMinRowPass1
FirstPassCheckMinCol: 
                      # Update minCol if col < minCol
                      blt t5, s2, UpdateMinColPass1
                      
FirstPassCheckMaxRow: 
                      # Update maxRow if row > maxRow
                      blt s1, t4, UpdateMaxRowPass1
                      
FirstPassCheckMaxCol: 
                      # Update maxCol if col > maxCol
                      blt s3, t5, UpdateMaxColPass1
                      
FirstPassContinue: 
                      addi t5, t5, 1
                      jal x0, FirstPassColLoop
                      
UpdateMinRowPass1: 
                      add s0, x0, t4
                      jal x0, FirstPassCheckMinCol
                      
UpdateMinColPass1: 
                      add s2, x0, t5
                      jal x0, FirstPassCheckMaxRow
                      
UpdateMaxRowPass1: 
                      add s1, x0, t4
                      jal x0, FirstPassCheckMaxCol
                      
UpdateMaxColPass1: 
                      add s3, x0, t5
                      jal x0, FirstPassContinue
                      
FirstPassNextRow: 
                      addi t4, t4, 1
                      jal x0, FirstPassRowLoop
                      
SecondPassSetup: 
                      # Initialize perimeter count (a1)
                      addi a1, x0, 0
                      
                      # Second pass: identify contour pixels and recolor
                      addi t4, x0, 0 # row
                      
SecondPassRowLoop: 
                      addi t0, x0, 50
                      bge t4, t0, DoneLoop
                      
                      addi t5, x0, 0 # col
                      
SecondPassColLoop: 
                      addi t0, x0, 50
                      bge t5, t0, SecondPassNextRow
                      
                      # index = row*50 + col
                      addi t0, x0, 50
                      mul t6, t4, t0
                      add t6, t6, t5
                      
                      # word index = index / 4
                      srli t0, t6, 2
                      
                      # byte offset = index % 4
                      andi t1, t6, 3
                      
                      slli t2, t0, 2
                      add t2, a0, t2 # address of word
                      
                      lw t3, 0(t2)
                      
                      # Extract pixel
                      addi t5, x0, 8
                      mul t6, t1, t5
                      srl t0, t3, t6
                      andi t0, t0, 0xFF
                      
                      # Check if pixel == 0xFF
                      addi t1, x0, 0xFF
                      bne t0, t1, SecondPassContinue
                      
                      # Determine if contour pixel
                      # Set isContour = 0 (t0)
                      addi t0, x0, 0
                      
                      # Check if on edge (row=0 or 49 or col=0 or 49)
                      beq t4, x0, SetContour
                      addi t1, x0, 49
                      beq t4, t1, SetContour
                      beq t5, x0, SetContour
                      beq t5, t1, SetContour
                      
                      # Not edge, check neighbors for black (0x00)
                      
                      # Check left neighbor pixel (row, col-1)
                      addi s4, t5, -1 # save col-1 in s4
                      add s5, x0, t4 # save row in s5
                      addi t0, x0, 0 # temp col
                      addi t1, x0, 0 # temp row
                      add t0, x0, s4 # t0 = col-1
                      add t1, x0, s5 # t1 = row
                      jal ra, GetPixelValue
                      beq a0, x0, SetContour
                      
                      # Check right neighbor pixel (row, col+1)
                      addi s4, t5, 1 # save col+1 in s4
                      add s5, x0, t4 # save row in s5
                      addi t0, x0, 0 # temp col
                      addi t1, x0, 0 # temp row
                      add t0, x0, s4 # t0 = col+1
                      add t1, x0, s5 # t1 = row
                      jal ra, GetPixelValue
                      beq a0, x0, SetContour
                      
                      # Check up neighbor pixel (row-1, col)
                      addi s5, t4, -1 # save row-1 in s5
                      add s4, x0, t5 # save col in s4
                      addi t0, x0, 0 # temp col
                      addi t1, x0, 0 # temp row
                      add t0, x0, s4 # t0 = col
                      add t1, x0, s5 # t1 = row-1
                      jal ra, GetPixelValue
                      beq a0, x0, SetContour
                      
                      # Check down neighbor pixel (row+1, col)
                      addi s5, t4, 1 # save row+1 in s5
                      add s4, x0, t5 # save col in s4
                      addi t0, x0, 0 # temp col
                      addi t1, x0, 0 # temp row
                      add t0, x0, s4 # t0 = col
                      add t1, x0, s5 # t1 = row+1
                      jal ra, GetPixelValue
                      beq a0, x0, SetContour
                      
                      # Not a contour pixel
                      jal x0, SecondPassContinue
                      
SetContour: 
                      addi t0, x0, 1
                      
                      # If isContour, recolor pixel to 0xAA
                      
                      # Clear byte in word to zero and set 0xAA
                      addi s6, x0, 0xFF
                      sll s6, s6, t6 # 0xFF << (8*offset)
                      xori s6, s6, -1 # mask to clear this byte (not)
                      
                      and s7, t3, s6 # clear byte
                      
                      addi s6, x0, 0xAA
                      sll s6, s6, t6 # 0xAA << (8*offset)
                      
                      or s7, s7, s6 # set byte to 0xAA
                      
                      sw s7, 0(t2)
                      
                      # Increment count perimeter a1
                      addi a1, a1, 1
                      
SecondPassContinue: 
                      addi t5, t5, 1
                      jal x0, SecondPassColLoop
                      
SecondPassNextRow: 
                      addi t4, t4, 1
                      jal x0, SecondPassRowLoop
                      
DoneLoop: 
                      # Set output registers for bounding box
                      # a2 = minRow*50 + minCol
                      addi t0, x0, 50
                      mul a2, s0, t0
                      add a2, a2, s2
                      
                      # a3 = maxRow*50 + maxCol
                      mul a3, s1, t0
                      add a3, a3, s3
                      
                      # a1 already has total perimeter count
                      
                      #YOUR SOLUTION ABOVE HERE
                      
End: 
                      addi a7, x0, 583 # The ecall 583 to check the answer 
                      ecall
                      addi a0, x0, 0 #Added for debugging purposes - to see if C is returning student results
                      jalr ra, ra, 0
                      
                      #-------------------------------------------------------
                      # Subroutine: GetPixelValue
                      # Inputs: t0 = col, t1 = row
                      # Output: a0 = pixel value (8-bit)
                      # Clobbers: t2-t6
GetPixelValue: 
                      # Check boundary (0 <= row,col < 50)
                      blt t1, x0, ReturnZero
                      addi t2, x0, 50
                      bge t1, t2, ReturnZero
                      blt t0, x0, ReturnZero
                      bge t0, t2, ReturnZero
                      
                      # index = row*50 + col
                      mul t2, t1, t2
                      add t2, t2, t0
                      
                      # word index = index / 4
                      srli t3, t2, 2
                      
                      # byte offset = index % 4
                      andi t4, t2, 3
                      
                      slli t5, t3, 2
                      
                      add t5, gp, t5 # base addr + offset (gp points to Map)
                      
                      lw t6, 0(t5)
                      
                      addi t2, x0, 8
                      mul t3, t4, t2
                      
                      srl t4, t6, t3
                      andi a0, t4, 0xFF
                      
                      jalr x0, ra, 0
                      
ReturnZero: 
                      addi a0, x0, 0
                      jalr x0, ra, 0
                      