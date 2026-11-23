.thumb
.equ DemonStanceID, SkillTester+4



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
ldr r1, DemonStanceID
.short 0xf800
cmp r0, #0
beq Done


mov r5, #0 
mov r6, #0 
mov r7, #0x1E
ItemLoop:
ldrb r0, [r4, r7]
cmp r0, #0xCE 
bne NotRakshasa
mov r5, #1
NotRakshasa:
cmp r0, #0xFE 
bne NotAsura
mov r6, #1
NotAsura:
add r7, #2
cmp r7, #0x26
ble ItemLoop

add r5, r5, r6 
cmp r5, #0
beq Done


ldrb r0, [r4, #0x19] 
cmp r5, #2
beq FullLuck
lsr r0, r0, #1
FullLuck:
mov r3, #0x5A
ldrh r1, [r4, r3]
add r1, r0
strh r1, [r4, r3]

Done:
pop {r4-r7}
pop {r0}
bx r0

.align 2
.ltorg

SkillTester:
@ POIN SkillTester
@ WORD DemonStanceID