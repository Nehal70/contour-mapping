//=================================================================
// Copyright 2025 Georgia Tech.  
// All rights reserved. Do not redistribute.
//=================================================================

/*
Student Name: Abhik Mojumdar
Date: 10/2/2025

ECE 2035 Project 1-1
--------------------------------------------
Contouring Assignment

- Load 2500 pixels (8-bit each) into memory
- Identify the contour around the WHITE region (0xFF)
- Replace contour pixels with 0xAA
- Compute:
   1. Contour length (# of boundary pixels)
   2. Index of upper-left white pixel in bounding box
   3. Index of lower-right white pixel in bounding box
*/

#include <stdio.h>
#include <stdlib.h>

#define DEBUG 0          // set to 0 before submission
#define ROWS 50
#define COLS 50
#define PIXELS (ROWS * COLS)
#define WORDS  (PIXELS / 4)

// prototypes
int Load_Mem(char *fname, int wMem[]);
int Load_N_Values(FILE *fp, int n, int arr[]);
void Show_Image(unsigned char *ptr);

int main(int argc, char *argv[]) {

    int WordMem[WORDS];                  // word-based view
    unsigned char *Pixels = (unsigned char *)WordMem;   // byte view

    int contourLen = 0;
    int top = ROWS, left = COLS, bottom = -1, right = -1;
    int UL_index, LR_index;

    // require exactly one input argument
    if (argc != 2) {
        printf("usage: %s inputfile\n", argv[0]);
        exit(1);
    }

    // load pixel data into memory
    if (Load_Mem(argv[1], WordMem) != WORDS) {
        printf("Invalid data in input file.\n");
        exit(1);
    }

    if (DEBUG) {
        printf("Debugging enabled...\n");
    }

    // === pass 1: locate bounding box of white region ===
    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLS; c++) {
            unsigned char val = Pixels[r * COLS + c];
            if (val == 0xFF) {
                if (r < top)    top = r;
                if (r > bottom) bottom = r;
                if (c < left)   left = c;
                if (c > right)  right = c;
            }
        }
    }

    // === pass 2: mark contour pixels and count ===
    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLS; c++) {

            if (Pixels[r * COLS + c] == 0xFF) {
                int boundary = 0;

                // edge of image
                if (r == 0 || r == ROWS - 1 || c == 0 || c == COLS - 1) {
                    boundary = 1;
                } else {
                    // neighbor check
                    if (Pixels[r * COLS + (c - 1)] == 0) boundary = 1;
                    if (Pixels[r * COLS + (c + 1)] == 0) boundary = 1;
                    if (Pixels[(r - 1) * COLS + c] == 0) boundary = 1;
                    if (Pixels[(r + 1) * COLS + c] == 0) boundary = 1;
                }

                if (boundary) {
                    Pixels[r * COLS + c] = 0xAA;   // mark contour
                    contourLen++;
                }
            }
        }
    }

    // bounding box indices
    UL_index = top * COLS + left;
    LR_index = bottom * COLS + right;

    if (DEBUG) {
        Show_Image(Pixels);
    }

    printf("The contour values are %d:%d:%d (length:upperleft:lowerright)\n",
            contourLen, UL_index, LR_index);

    return 0;
}

//-------------------------------------------------------------
// File loading helpers
//-------------------------------------------------------------
int Load_Mem(char *fname, int wMem[]) {
    FILE *fp = fopen(fname, "r");
    if (!fp) {
        printf("Error: cannot open %s\n", fname);
        return 0;
    }
    int count = Load_N_Values(fp, WORDS, wMem);
    fclose(fp);
    return count;
}

int Load_N_Values(FILE *fp, int n, int arr[]) {
    int addr, val, i;
    for (i = 0; i < n; i++) {
        if (fscanf(fp, "%d: %d", &addr, &val) != 2) {
            return i;
        }
        arr[i] = val;
    }
    return n;
}

//-------------------------------------------------------------
// Visual display of pixel grid (50x50)
//-------------------------------------------------------------
void Show_Image(unsigned char *p) {
    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLS; c++) {
            unsigned char pix = p[r * COLS + c];
            switch (pix) {
                case 0:    printf("\e[1;30m"); break;   // black
                case 0xAA: printf("\e[1;34m"); break;   // contour
                case 0xFF: printf("\e[1;37m"); break;   // white
            }
            printf("*\e[1;37m");
        }
        printf("\n");
    }
}