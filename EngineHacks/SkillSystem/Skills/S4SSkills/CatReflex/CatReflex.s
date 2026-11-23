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

mov r1, #0x7E
mov r2, #1
strb r2, [r4, r1]

Done:
pop {r4-r7}
pop {r0}
bx r0

.align 2
.ltorg

SkillTester:
@ POIN SkillTester
@ WORD CatReflexID

