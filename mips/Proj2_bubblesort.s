.data
list: .word 93, 84, 70, 64, -91, 74, -38, 57, 13, -82 #array
#size: .word ? #size - 1 = n, DOES NOT WORK ?
.text
.globl main

#bubblesort
main: lui $at, 4097 # la $s1, list #load address of array
nop
nop
nop
nop
ori $s1, $at, 0
li $s0, 9 #elements of array - 1, SET TO SIZE OF ARRAY - 1
addi $t0, $0, 0 #i = 0
j Test1 
nop
nop
nop
Loop1: addi $t1, $0, 0 #j = 0
addi $t6, $s1, 0 #reset to beginning of array
addi $t7, $s1, 4 #reset to second element of array
beq $0, $0, Test2 
nop
nop
nop
swap: addi $t5, $t2, 0 #temp = arr[j]
addi $t2, $t3, 0 #x = y
nop
nop
nop
addi $t3, $t5, 0 #y = temp
sw $t2, 0($t6) #store the flipped x that was y 
nop
nop
nop
sw $t3, 0($t7) #store the flipped y that was x
j Check
nop
nop
nop
Test3: lw $t2, 0($t6) #arr[j]
lw $t3, 0($t7) #arr[j+1]
nop
nop
nop
nop
slt $t4, $t3, $t2 #arr[j+1] < arr[j] 
nop
nop
nop
nop
bne $t4, $0, swap
nop
nop
nop
Check: addi $t1, $t1, 1 #j++
addi $t6, $t6, 4 #&arr[j]++
addi $t7, $t7, 4 #&arr[j+1]++
nop
nop
Test2: slt $t4, $t1, $s0 #j < n - 1
nop
nop
nop
nop
bne $t4, $0, Test3 
nop
nop
nop
addi $t0, $t0, 1 #i++
nop
nop
nop
nop
Test1: slt $t4, $t0, $s0 #i < n - 1
nop
nop
nop
nop
bne $t4, $0, Loop1 
nop
nop
nop
halt
