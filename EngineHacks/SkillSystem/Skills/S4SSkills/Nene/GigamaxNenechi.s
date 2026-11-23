.equ UnderdogID, SkillTester+4

.thumb

push {r4-r7,lr}
mov r4, r0
mov r5, r1

ldr r1, =0x0203A4EC
cmp r4, r1
beq IsBattleUnit
add r1, #0x80
cmp r4, r1
bne Done
IsBattleUnit:

ldr r3, SkillTester
mov lr, r3
mov r0, r4
ldr r1, UnderdogID
.short 0xf800
cmp r0, #0
beq Done


ldrb r0, [r4, #0x08]
ldrb r1, [r5, #0x08]
sub r1, r1, r0
cmp r1, #5
blt Done


ldrb r0, [r4, #0x14] 
add r0, #10
strb r0, [r4, #0x14]
ldrb r0, [r4, #0x16] 
add r0, #10
strb r0, [r4, #0x16]
mov r3, #0x3A 
ldrb r0, [r4, r3]
add r0, #10
strb r0, [r4, r3]


mov r3, #0x5A 
ldrh r0, [r4, r3]
add r0, #10
strh r0, [r4, r3]
mov r3, #0x5E 
ldrh r0, [r4, r3]
add r0, #10
strh r0, [r4, r3]
mov r3, #0x62 
ldrh r0, [r4, r3]
add r0, #20
strh r0, [r4, r3]

Done:
pop {r4-r7}
pop {r0}
bx r0

.align 2
.ltorg

SkillTester:
@ POIN SkillTester
@ WORD UnderdogID
