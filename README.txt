-Architecture Assignment 2023
-Program: increase_brightness.asm

Description:
The program reads in a colour PPM and increase each RGB value by 10. If the addition of 10 increases the value over 255, it stores the value as 255.

Features:
- The program reads an input of a PPM P3 image and writes the modified RGB values on a new PPM P3 image. After execution it displayed the average of all RGB values of the original image file, as well as the averages of the new image file as a double on the console.
- Both images can be displayed with a image editor
- The input PPM P3 has a header with it's specifications:
  It is assumed that the input image provided will always be 64x64 pixels in size and that the input
  image header will always take the form:
		P3 	Type of PPM file	
		# Hse	File comments
		64 64	Number of rows and columns in the image
		255	Maximum value possible
               
Usage:
1. Download the file to a local storage space on your PC
2. Specify the input and output files path and filenames in line 2 and 3 of the program code in the
   data section
3. Use QtSpim or MARS to run the program 
4. You can check the output image specified in the file path
5. The program will stop automatically when done executing

- Program: greyscale

Description:
The program reads in a colour PPM P3 image and convert this to a greyscale PPM P2 image. A greyscale pixel value is calculated by finding the average of its RGB values. Decimals are rounded down to the nearest whole number.

Features:
- The program reads an input of a PPM P3 image and writes the modified RGB values on a new PPM P2 image
- Both images can be displayed with a image editor
- The input PPM P2 has a header with it's specifications:
  It is assumed that the input image provided will always be 64x64 pixels in size and that the input
  image header will always take the form:
		P2 	Type of PPM file	
		# Jt2	File comments
		64 64	Number of rows and columns in the image
		255	Maximum value possible

Usage: 
1. Download the file to a local storage space on your PC
2. Specify the input and output files path and filenames in line 2 and 3 of the program code in the
   data section
3. Use QtSpim or MARS to run the program
4. You can check the output image specified in the file path
5. The program will stop automatically when done executing

Credits

-Developed by Mxolisi Khumalo