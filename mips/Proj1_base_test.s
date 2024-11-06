.data
list: .word 0 #array
.text
.globl main

main:
#add, addi, addiu, addu, and, andi, lui, lw, nor, xor, xori, or,
#ori, slt, slti, sll, srl, sra, sw, sub, subu, ALL VALUES IN DECIMAL
la $s0, list
addi $t0, $t0, -100    #t0 = 0 + (-100) = -100 
addiu $t1, $t1, -100   #t1 = 0 + (-100) = -100
add $t2, $t0, $t1      #t2 = $t0 + $t1 = -200
addu $t3,  $t1, $t2    #t3 = $t1 + $t2 = -300
and $t4, $t2, $t3      #t4 = $t2 and $t3 = -200 and -300 = -496
andi $t5, $t4, 100     #t5 = $t4 andi 100 = -496 andi 100 = 0
lui $t6, 100           #t6 = 100,0000000000000000 
sw $t6, 0($s0)         #0($s0) = $t6 = 100,0000000000000000 
lw $t7, 0($s0)         #t7 = 0($s0) = 100,0000000000000000
nor $t0, $t0, $t1      #t0 = $t0 nor $t1 = -100 nor -100 = 99
xor $t1, $t0, $t1      #t1 = $t0 xor $t1 = 99 xor -100 = -1
xori $t2, $t1, 100     #t2 = $t1 xori 100 = -1 xori 100 = -101
or $t3, $t2, $t1       #t3 = $t2 or $t1 = -101 or -1 = -1
ori $t4, $t3, 100      #t4 = $t3 ori 100 = -1 ori 100 = -1
slt $t5, $t4, $t3      #t5 = $t4 < $t3 = -1 < -1 = 0
slti $t6, $t5, 100     #t6 = $t5 < -100 = 0 < 100 = 1
sll $t7, $t6, 10       #t7 = $t6 << 10 = 1 << 10 = 1024
srl $t0, $t7, 10       #t0 = $t7 >> 10 = 1024 >> 10 = 1 
sra $t1, $t0, 10       #t1 = $t0 >>> 10 = 1 >> 10 = 0
sub $t2, $t1, $t0      #t2 = $t1 - $t0 = 0 - 1 = -1
subu $t3, $t2, $t1     #t3 = $t2 - $t1 = -1 - 0 = -1

halt
