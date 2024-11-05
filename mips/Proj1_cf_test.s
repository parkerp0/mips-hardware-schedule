.data
.text
.globl main

main:
#beq, bne, j, jal, jr, call depth of 5
addi $t1, $0, 1
START: beq $0, $0, JUMP
SECOND: bne $0, $t1, TARGET
DEPTHS: jal depth1
j END
depth1: addi $t0, $ra, 0
jal depth2
jr $t0
depth2: addi $t1, $ra, 0
jal depth3
jr $t1
depth3: addi $t2, $ra, 0
jal depth4
jr $t2
depth4: addi $t3, $ra, 0
jal depth5
jr $t3
depth5: jr $ra
JUMP: j SECOND
TARGET: j DEPTHS
END: 

halt