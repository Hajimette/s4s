@Tonjok: At 1 range, if a wind tome is in the inventory, adds the unit's Magic to Attack
@(physical weapons only; magic weapons already use Magic).
@Wind tome item IDs: 0xBD, 0xBE, 0xBF, 0x3E

.equ TonjokID, SkillTester+4

.thumb

push {r4-r7,lr}

@goes in the battle loop AFTER the stat routines (BC_Power etc.), because it changes
@Attack (+0x5A) and BC_Power would overwrite it if Tonjok ran before it.
@r0 is the unit being calculated
@r1 is its opponent

mov r4, r0

@only touch the real battle structs (gBattleActor 0x0203A4EC, gBattleTarget 0x0203A56C)
ldr r1, =0x0203A4EC
cmp r4, r1
beq IsBattleUnit
add r1, #0x80
cmp r4, r1
bne Done
IsBattleUnit:

@has Tonjok?
ldr r3, SkillTester
mov lr, r3
mov r0, r4
ldr r1, TonjokID
.short 0xf800
cmp r0, #0
beq Done

@range 1 only
ldr r0, =0x0203A4D4 @battle stats
ldrb r0, [r0, #2] @range
cmp r0, #1
bgt Done

@physical weapons only (same test SpurMag uses, inverted)
mov r1, #0x4c @weapon ability word
ldr r1, [r4, r1]
mov r2, #0x42
tst r1, r2
bne Done

@look for a wind tome in the 5 inventory slots (item ID is the low byte)
mov r5, #0x1E
ItemLoop:
ldrb r0, [r4, r5]
cmp r0, #0xBD
beq Found
cmp r0, #0xBE
beq Found
cmp r0, #0xBF
beq Found
cmp r0, #0x3E
beq Found
add r5, #2
cmp r5, #0x26
ble ItemLoop
b Done

Found:
@real Unit* from the deployment byte (same as Synergy does)
ldrb r0, [r4, #0x0B]
ldr r3, GetUnitPtr
mov lr, r3
.short 0xf800
cmp r0, #0
beq Done

@Magic, from the Str/Mag split's getter
ldr r3, MagGetterPtr
mov lr, r3
.short 0xf800

@Attack += Magic
mov r1, #0x5A
ldrh r2, [r4, r1]
add r2, r0
strh r2, [r4, r1]

Done:
pop {r4-r7}
pop {r0}
bx r0

.align 2
.ltorg

GetUnitPtr:
.word 0x08019430 @GetUnit (from FE8_clean.sym)
MagGetterPtr:
.word 0x080191B8 @MagGetter from the Str/Mag split

SkillTester:
@ POIN SkillTester
@ WORD TonjokID
