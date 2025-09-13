.data
    inputFile:  .asciiz "/Users/mxolisikhumalo/Desktop/ARCH/ACRH_Assignment/sample_images/house_64_in_ascii_cr.ppm"
    outputFile: .asciiz "/Users/mxolisikhumalo/Desktop/ARCH/ACRH_Assignment/testWriteFile2"
    in_buffer:  .space 65000
    out_buffer: .space 65000
    line:       .space 3
    newline:    .asciiz  "\n"
    avg_value_message_ori: .asciiz "Average pixel value of the original image:\n"
    avg_value_message_fin: .asciiz "Average pixel value of the new image:\n"

.text
.globl main

main:
    # Open input file to read
    li  $v0,13           	# open_file syscall code = 13
    la  $a0,inputFile     	# get the file name
    li  $a1,0               # file flag = read (0)
    syscall
    move $s0,$v0        	# save the file descriptor. $s0 = file
    move
    # Read the file contents
    li  $v0, 14		        # read_file syscall code = 14
    move $a0,$s0		    # file descriptor
    la  $a1,in_buffer    	# buffer that holds the string of the input file
    la  $a2,65000		    # hardcoded buffer length
    syscall

    # Close the input file
    li  $v0, 16              # close_file syscall code (16)
    move $a0, $s0
    syscall

    la  $a2, out_buffer     # assign output buffer to $a2
    la  $a1, in_buffer      # assign input buffer
    la  $s2, line           # assign the single line buffer to $s2
    move $s7, $zero         # final sum
    li $t7, 23
    move $s5, $zero         # set the input lines counter

store_header:
    move $t0, $zero         # set header counter to 0

change_format:
    lb  $t1, 1($a1)             # load byte of input buffer to register
    li  $t2, 1
    sub $t1, $t1, $t2           # change P3 to P2
    sb  $t1, 1($a1)             # store that byte to the output buffer

store_loop:
    beq $t0, 23, start    # store the first 22 bytes of the input file to output buffer
    lb  $t1, 0($a1)             # load byte of input buffer to register
    sb  $t1, 0($a2)             # store that byte to the output buffer
    addi $a1, $a1, 1            # move to the next byte of input buffer
    addi $a2, $a2, 1            # move to next space of output s_buffer
    addi $t0, $t0, 1            # increment the header counter
    j store_loop

    
start:
    move $t6, $zero             # initiate pixel counter
    move $s6, $zero             # where we store the sum of the pixel values

line_manipulator:
    li   $s4, 13                # null terminator identifier
    move $t0, $zero             # set the single line loop counter to zero

# load RPG value to line buffer
line_loop:
    lb  $t1, 0($a1)             # load byte from input buffer
    sb  $t1, 0($s2)             # store byte in a line buffer
    beq $t1, $s4, line_done     # if end of the line branch to line done
    addi $a1, $a1, 1            # move to the next byte of input buffer
    addi $s2, $s2, 1            # move to next space in line buffer
    addi $t0, $t0, 1            # increment line counter
    j line_loop

line_done:
    addi $t6, $t6, 1            # increment pixel counter
    addi $a1, $a1, 2            # move to the starting byte of next line in the input buffer
    sub $s2, $s2, $t0           # return to starting index of the line buffer

# convert the line to a integer
    move $s3, $zero             # register to store intiger version of line
    li  $t3, 48                 # load uniq value of zero
    li  $t5, 10                 # load the value of 10
    move $t0, $zero

loop_convert:
    lb  $t1, 0($s2)             # load byte from the line buffer
    beq $t1, $s4, end_loop      # if end of the string, branch to end_loop
    addi $s2, $s2, 1            # move to the next byte in line buffer
    addi $t0, $t0, 1
    sub $t4, $t1, $t3           # convert the string to integer
    mul $s3, $s3, $t5           # move the integer to the left once
    add $s3, $s3, $t4           # add the integer to the integer buffer
    j loop_convert

end_loop:

    sub $s2, $s2, $t0           # move to the first char of line buffer
    add $s6, $s6, $s3           # add pixel value to the sum of each pixel values
    bne $t6, 3, line_manipulator

    li  $t1, 300
    blt $s6, $t1, two_dig_ave  # if the average is a 2 digit value
    addi $s2, $s2, 2           # move to the last char of line buffer

# calculating the averages
calc_ave:
    li  $t2, 3
    div $s6, $t2                # divide the sum of the pixel value by 3
    mflo $s3                    # get the average pixel value
    j comp_done

# for double digit averages
two_dig_ave:
    addi $s2, $s2, 1
    j calc_ave

comp_done:
    li  $t2, 1                  # set temporary register to use in sub operation
    li  $t5, 10                 # load the value 10

# Convert RPG sum to string
convert_loop:
    div $s3, $t5                # divide $s3 by 10
    mfhi $t1                    # get the remainder
    addi $t1, $t1, 48           # convert remainder to ASCII ('0' to '9')
    sb $t1, 0($s2)              # store the digit in the string
    sub $s2, $s2, $t2           # move the buffer pointer to the next position
    mflo $s3                    # get the quotient

    bnez $s3, convert_loop      # repeat until quotient is zero
    addi $s2, $s2, 1            # move the index of line buffer to first byte

#write line to out_buffer
    move $t0, $zero             # set loop counter to zero

line_write_loop:
    lb  $t1, 0($s2)             # load byte from line buffer
    sb  $t1, 0($a2)             # store byte to the output buffer
    beq $t1, $s4, line_write_done    # if byte is not the the end of the string
    addi $a2, $a2, 1            # move to the next space in the outputh buffer
    addi $s2, $s2, 1            # move to the next byte in the line buffer
    addi $t0, $t0, 1            # increment the loop counter
    addi $t7, $t7, 1            # increment the loop counter
    j line_write_loop

line_write_done:
    sub $s2, $s2, $t0           # reset the line buffer to its original(initial) address/index
    addi $a2, $a2, 1            # move the output buffer index to the start of the next line
    addi $t7, $t7, 1
    addi $s5, $s5, 1            # increment the input lines counter
    bne $s5, 4096, start           # if at end of the file, write to output file

write_to_ouput:
    # Open output file to write
    li  $v0, 13              # open_file syscall code = 13
    la  $a0, outputFile      # get the file name
    li  $a1, 1               # file flag = write (1)
    syscall
    move $s1,$v0            # save the file descriptor. $s1 = file

write:
    # Write to output file
    li  $v0, 15		        # write_file syscall code = 15
    move $a0, $s1	        # file descriptor
    la  $a1, out_buffer	    # the string that will be written
    move $a2, $t7	    # length of the fileWords string
    syscall

close:
    # Close the output file
    li  $v0, 16
    move $a0, $s1
    syscall

exit:
    li  $v0, 10
    syscall