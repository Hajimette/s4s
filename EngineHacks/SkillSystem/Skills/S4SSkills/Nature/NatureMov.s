@Nature, part 1 of 2 (start of phase): +2 Mov while the unit is standing on forest at the start of the phase.
@Same layout as HydrophobicMov.s / OddFooted.s (lyn style).
@
@Needs, defined in the event file (see the install notes):
@   NatureMovAmount_Link   word, the Mov bonus (2)
@   NatureTerrainList      bytes, the forest terrain IDs, ended with a 0
@
@The unit's tile is read from the terrain map (map size 0x0202E4D4, terrain map 0x0202E4DC).
@Mov buffs lose DebuffRestore/BuffDeplete per turn like any buff, and the check repeats every phase,
@so the bonus stays while the unit starts its phases in the forest.

.thumb

.type NatureMov, %function
.global NatureMov

NatureMov:
push {r4-r7, lr}
@ given r0 = unit
mov r4, r0 @ unit

mov r0, r4
ldr r1, =DebuffStatBitOffset_Mov @ bit offset
ldr r1, [r1]
ldr r2, =NatureMovAmount_Link
ldr r2, [r2]
bl NatureApplyBuff

@ buff animation, Mov only (MovAnim 0x40)
mov r0, r4 @ unit
mov r1, #0x40 @ anim bits
mov r2, #0 @ range self
bl StartBuffFx

pop {r4-r7}
pop {r0}
bx r0
.ltorg


@ r0 = unit, r1 = bit offset of the stat, r2 = amount (no animation here)
NatureApplyBuff:
push {r4-r7, lr}
mov r4, r0 @ unit
mov r5, r1 @ bit offset
mov r6, r2 @ amount

mov r0, r4 @ unit
bl GetUnitDebuffEntry
mov r7, r0 @ debuff entry
mov r1, r5 @ bit offset
ldr r2, =DebuffStatNumberOfBits_Link
ldr r2, [r2]
bl UnpackData_Signed
cmp r0, r6 @ old value vs new value
bgt NatureApplyDone
cmp r0, #0
bge NatureApplyUse
add r6, r0 @ negative, so reduce the debuff
NatureApplyUse:
mov r0, r7 @ debuff entry
mov r1, r5 @ bit offset
ldr r2, =DebuffStatNumberOfBits_Link
ldr r2, [r2]
mov r3, r6 @ value
bl PackData_Signed
NatureApplyDone: @ current stat is already higher than what we'd set it to

pop {r4-r7}
pop {r0}
bx r0
.ltorg


@ Usability check for StartOfTurn_BuffSkillTable.
@ Assumes r0 = unit, like the effect function above. Returns 1 if the unit stands on a listed terrain, else 0.
.global IsNatureApplicable
.type IsNatureApplicable, %function

IsNatureApplicable:
push {r4, lr}
mov r4, r0 @ unit

ldrb r0, [r4, #0x10] @ x
ldrb r1, [r4, #0x11] @ y

ldr r2, =0x0202E4D4 @ map size (width, height halfwords)
ldrh r3, [r2]
cmp r0, r3
bhs NatureNo @ off the map (an undeployed unit has x = 0xFF)
ldrh r3, [r2, #2]
cmp r1, r3
bhs NatureNo

ldr r2, =0x0202E4DC @ terrain map
ldr r2, [r2] @ table of row pointers
lsl r1, r1, #2
add r2, r2, r1
ldr r2, [r2] @ this row
ldrb r0, [r2, r0] @ terrain ID under the unit

ldr r1, =NatureTerrainList
NatureListLoop:
ldrb r2, [r1]
cmp r2, #0
beq NatureNo @ end of the list
cmp r2, r0
beq NatureYes
add r1, #1
b NatureListLoop

NatureNo:
mov r0, #0
b NatureExit

NatureYes:
mov r0, #1

NatureExit:
pop {r4}
pop {r1}
bx r1
.ltorg

