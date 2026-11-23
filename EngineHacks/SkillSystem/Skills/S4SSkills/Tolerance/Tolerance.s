.thumb
.equ ToleranceID, SkillTester+4

push {r4-r7,lr}
mov r4, r0
mov r5, r1

ldr r1, =0x0203A56C
cmp r4, r1
bne Done

ldr r3, SkillTester
mov lr, r3
mov r0, r4
ldr r1, ToleranceID
.short 0xf800
cmp r0, #0
beq Done

ldrb r0, [r4, #0x0B]
ldr r3, GetUnitPtr
mov lr, r3
.short 0xf800
cmp r0, #0
beq Done
ldr r3, MagGetterPtr
mov lr, r3
.short 0xf800
mov r6, r0 @Magic

@raw Res += Magic
ldrb r0, [r4, #0x18]
add r0, r6
strb r0, [r4, #0x18]

mov r1, #0x4c 
ldr r1, [r5, r1]
mov r2, #0x42
tst r1, r2
beq Done
mov r3, #0x5C
ldrh r0, [r4, r3]
add r0, r6
strh r0, [r4, r3]

Done:
pop {r4-r7}
pop {r0}
bx r0

.align 2
.ltorg

GetUnitPtr:
.word 0x08019430 
MagGetterPtr:
.word 0x080191B8 

SkillTester:
@ POIN SkillTester
@ WORD ToleranceID

