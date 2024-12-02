.data
list: .word 0 #array
.text
.globl main

j main

link: nop
nop
jr $ra

main:
#Xadd, Xaddi, Xaddiu, Xaddu, Xand, Xandi, Xlui, xlw, xnor, xxor, xxori, xor,
#xori, xslt, xslti, xsll, xsrl, xsra, Xsw, xsub, xsubu
#xbeq, xbne, xj, xjal, xjr 
#ALL VALUES IN DECIMAL
#la $s0, list
lui $at, 4097
nop
nop
ori $s0, $at, 0
addi $t0, $t0, -100    #t0 = 0 + (-100) = -100 
addiu $t1, $t1, -100   #t1 = 0 + (-100) = -100
andi $s1, $0, 100      #s1 = 0 AND 100 = 0
nop
add $t2, $t0, $t1      #t2 = $t0 + $t1 = -100 + -100 = -200
and $t2, $t0, $t1      #t2 = $t0 AND $t1 = -100 AND -100 = -100
addu $t2, $t0, $t1     #t2 = $t0 + $t1 = -300
beq $s0, $0 main
nop
nop
lui $t0, 100           #$t0 = 100,0000000000000000
nop
nop
sw $t0, 0($s0)         #0($s0) = $t0 = 100,0000000000000000
sub $t3, $t2, $t2     #t5 = $t4 andi 100 = -496 andi 100 = 0
lui $t6, 100           #t6 = 100,0000000000000000 
nop
nop
sw $t6, 0($s0)         #0($s0) = $t6 = 100,0000000000000000 
lw $t7, 0($s0)         #t7 = 0($s0) = 100,0000000000000000
nor $t0, $t0, $t1      #t0 = $t0 nor $t1 = -100 nor -100 = 99
nop
nop
xor $t1, $t0, $t1      #t1 = $t0 xor $t1 = 99 xor -100 = -1
nop
nop
xori $t2, $t1, 100     #t2 = $t1 xori 100 = -1 xori 100 = -101
nop
nop
or $t3, $t2, $t1       #t3 = $t2 or $t1 = -101 or -1 = -1
j next
next: nop
nop
ori $t4, $t3, 100      #t4 = $t3 ori 100 = -1 ori 100 = -1
nop
nop
slt $t5, $t4, $t3      #t5 = $t4 < $t3 = -1 < -1 = 0
nop
nop
slti $t6, $t5, 100     #t6 = $t5 < -100 = 0 < 100 = 1
nop
nop
sll $t7, $t6, 10       #t7 = $t6 << 10 = 1 << 10 = 1024
nop
nop
srl $t0, $t7, 10       #t0 = $t7 >> 10 = 1024 >> 10 = 1 
nop
nop
sra $t1, $t0, 10       #t1 = $t0 >>> 10 = 1 >> 10 = 0
jal link
nop
nop
sub $t2, $t1, $t0      #t2 = $t1 - $t0 = 0 - 1 = -1
nop
nop
bne $t2, $t2, main
nop
nop
subu $t3, $t2, $t1     #t3 = $t2 - $t1 = -1 - 0 = -1

#halt
