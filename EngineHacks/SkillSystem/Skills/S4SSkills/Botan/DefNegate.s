@DefNegate: While this unit is in combat, the opponent's Def/Res is reduced by 20%

.equ DefNegateID, SkillTester+4

.thumb

push {r4-r7,lr}

@goes in the battle loop.
@r0 is the unit being calculated
@r1 is its opponent

mov r4, r0
mov r5, r1

ldr r1, =0x0203A4EC
cmp r4, r1
beq IsBattleUnit
add r1, #0x80
cmp r4, r1
bne Done
IsBattleUnit:

@Opps have DefNegate?
ldr r3, SkillTester
mov lr, r3
mov r0, r5
ldr r1, DefNegateID
.short 0xf800
cmp r0, #0
beq Done

@Defense -= Defense / 5
mov r3, #0x5C @battle Defense (halfword)
ldrh r0, [r4, r3]
mov r1, #205 @x*205 >> 10 = x/5 (exact for x < 1024)
mov r2, r0
mul r2, r1
lsr r2, #10
sub r0, r0, r2
strh r0, [r4, r3]

Done:
pop {r4-r7}
pop {r0}
bx r0

.align 2
.ltorg

SkillTester:
@ POIN SkillTester
@ WORD DefNegateID
