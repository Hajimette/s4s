.equ AdrenalineID, SkillTester+4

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

ldr r3, SkillTester
mov lr, r3
mov r0, r4
ldr r1, AdrenalineID
.short 0xf800
cmp r0, #0
beq Done


ldrb r0, [r4, #0x12] 
ldrb r1, [r4, #0x13] 
sub r5, r0, r1 @r5 = bonus
cmp r5, #0
ble Done 

ldrb r0, [r4, #0x14] 
add r0, r5
strb r0, [r4, #0x14]
mov r3, #0x3A 
ldrb r0, [r4, r3]
add r0, r5
strb r0, [r4, r3]
ldrb r0, [r4, #0x16] 
add r0, r5
strb r0, [r4, #0x16]


mov r3, #0x5A
ldrh r0, [r4, r3]
add r0, r5
strh r0, [r4, r3]


mov r3, #0x5E
ldrh r0, [r4, r3]
add r0, r5
strh r0, [r4, r3]


mov r3, #0x62
ldrh r0, [r4, r3]
add r0, r5
add r0, r5
strh r0, [r4, r3]

Done:
pop {r4-r7}
pop {r0}
bx r0

.align 2
.ltorg

SkillTester:
@ POIN SkillTester
@ WORD AdrenalineID

