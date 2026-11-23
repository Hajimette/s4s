.thumb
.equ AdrenalineID, SkillTester+4

push {r4-r7,lr}

@goes in the battle loop AFTER the stat routines.
@r0 is the unit being calculated
@r1 is its opponent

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


ldrb r0, [r4, #0x12] @max HP
ldrb r1, [r4, #0x13] @current HP
sub r0, r0, r1
lsr r0, r0, #1
lsl r5, r0, #1 @r5 = bonus
cmp r5, #0
beq Done


ldrb r0, [r4, #0x14] @Str
add r0, r5
strb r0, [r4, #0x14]
ldrb r0, [r4, #0x16] @Spd
add r0, r5
strb r0, [r4, #0x16]


mov r1, #0x4c @this unit's weapon ability word
ldr r1, [r4, r1]
mov r2, #0x42
tst r1, r2
bne SkipAttack
mov r3, #0x5A
ldrh r0, [r4, r3]
add r0, r5
strh r0, [r4, r3]
SkipAttack:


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

