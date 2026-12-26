.equ CatReflexID, SkillTester+4

.thumb

push {r4-r7,lr}


mov r4, r0


ldr r1, =0x0203A4EC
cmp r4, r1
beq IsBattleUnit
add r1, #0x80
cmp r4, r1
bne Done
IsBattleUnit:


mov r1, #0x7E
mov r2, #0
strb r2, [r4, r1]


ldr r3, SkillTester
mov lr, r3
mov r0, r4
ldr r1, CatReflexID
.short 0xf800
cmp r0, #0
beq Done

mov r5, #0 @enemy count

ldrb r0, [r4, #0x0B]
mov r1, #0x80
tst r0, r1
bne EnemyUnit
mov r6, #0x81 
mov r7, #0xC0
b Loop
EnemyUnit:
mov r6, #1 
mov r7, #0x80

Loop:
mov r0, r6
ldr r3, GetUnitPtr
mov lr, r3
.short 0xf800
cmp r0, #0
beq Next
ldr r1, [r0] 
cmp r1, #0
beq Next


ldr r1, [r0, #0x0C]
mov r2, #0x0C
tst r1, r2
bne Next


ldrb r1, [r0, #0x10]
ldrb r2, [r4, #0x10]
sub r1, r1, r2
asr r3, r1, #31
eor r1, r3
sub r1, r1, r3
ldrb r2, [r0, #0x11]
ldrb r3, [r4, #0x11]
sub r2, r2, r3
asr r3, r2, #31
eor r2, r3
sub r2, r2, r3
add r1, r2
cmp r1, #3 
bgt Next
add r5, #1

Next:
add r6, #1
cmp r6, r7
blt Loop

cmp r5, #3 
blt Done


mov r1, #0x7E
mov r2, #1
strb r2, [r4, r1]

Done:
pop {r4-r7}
pop {r0}
bx r0

.align 2
.ltorg

GetUnitPtr:
.word 0x08019430 

SkillTester:
@ POIN SkillTester
@ WORD CatReflexID