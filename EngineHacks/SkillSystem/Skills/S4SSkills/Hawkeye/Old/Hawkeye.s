.thumb

.global Mark
.type Mark, %function
Mark:
push {r4-r7, lr}

@check if dead
ldrb r0, [r4, #0x13]
cmp r0, #0x00
beq End_Mark

@check if attacked this turn
ldrb r0, [r6, #0x11] @action taken this turn
cmp r0, #0x2 @attack
bne End_Mark
ldrb r0, [r6, #0x0C] 
ldrb r1, [r4, #0x0B] 
cmp r0, r1 
bne End_Mark


ldrb r0, [r5, #0x13]
cmp r0, #0
beq End_Mark


ldrb r0, [r5, #0x0B]
eor r0, r1
mov r2, #0x80
tst r0, r2
beq End_Mark

@does the unit have the skill?
mov r0, r4
ldr r1, =HawkeyeID
lsl r1, r1, #24 
lsr r1, r1, #24
bl SkillTester
cmp r0, #0
beq End_Mark

@debuff entry of the marked enemy
mov r0, r5
bl GetUnitDebuffEntry
mov r6, r0 


mov r7, #0 
Mark_Loop:
ldr r0, =DebuffStatBitOffset_Mag
ldr r5, [r0, r7] 
mov r0, r6
mov r1, r5
ldr r2, =DebuffStatNumberOfBits_Link
ldr r2, [r2]
bl UnpackData_Signed 
mov r3, r0
sub r3, #10 
mov r0, r6
mov r1, r5
ldr r2, =DebuffStatNumberOfBits_Link
ldr r2, [r2]
bl PackData_Signed
add r7, #4
cmp r7, #24 
ble Mark_Loop

End_Mark:
pop {r4-r7}
pop {r0}
bx r0
.ltorg

