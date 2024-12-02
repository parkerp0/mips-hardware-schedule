.data
list: .word 93, 84, 70, 64, -91, 74, -38, 57, 13, -82 
.text
.globl main

main: la $s1, list 
lw $t0, 0($s1)
addi $t1, $0, 1
addi $t1, $0, 1
halt