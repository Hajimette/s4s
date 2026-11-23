.equ HarmlessID, SkillTester+4

.thumb

push {r4-r7,lr}
mov r4, r0

ldr r1, =0x0203A56C
cmp r4, r1
bne Done

ldr r3, SkillTester
mov lr, r3
mov r0, r4
ldr r1, HarmlessID
.short 0xf800
cmp r0, #0
beq Done

mov r3, #0x62 @battle Avoid (halfword)
ldrh r0, [r4, r3]
add r0, #200
strh r0, [r4, r3]

Done:
pop {r4-r7}
pop {r0}
bx r0

.align 2
.ltorg

SkillTester:
@ POIN SkillTester
@ WORD HarmlessID
