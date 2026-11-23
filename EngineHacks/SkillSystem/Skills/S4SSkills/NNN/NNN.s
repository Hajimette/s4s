.thumb

.global NNN
.type NNN, %function
NNN:
push {r4-r7, lr}


mov r0, r4
mov r1, r5
ldr r2, =0x0203A958 
bl PostBattleFunc_Killed
cmp r0, #0
beq End_NNN


mov r0, r4
ldr r1, =NNNID
lsl r1, r1, #24 
lsr r1, r1, #24
bl SkillTester
cmp r0, #0
beq End_NNN

mov r0, r4
bl GetUnitDebuffEntry
mov r6, r0 


mov r0, r6
ldr r1, =DebuffStatBitOffset_Spd
ldr r1, [r1]
bl NNN_ApplyStat


mov r0, r6
ldr r1, =DebuffStatBitOffset_Skl
ldr r1, [r1]
bl NNN_ApplyStat


ldr r3, =0x030004B8 
mov r2, #0x06 
str r2, [r3, #4*3] 
ldr r0, =ShowBuffEvent
mov r1, #1 
ldr r3, =0x0800D07C 
mov lr, r3
.short 0xf800

End_NNN:
pop {r4-r7}
pop {r0}
bx r0
.ltorg


@ r0 = debuff entry, r1 = bit offset of the stat
NNN_ApplyStat:
push {r4-r7, lr}
mov r4, r0 @ entry
mov r5, r1 @ bit offset

mov r0, #0 
ldr r1, =TakerSkillsStackable_Link
ldr r1, [r1]
cmp r1, #1
bne NNN_Overwrite
mov r1, r5
ldr r2, =DebuffStatNumberOfBits_Link
ldr r2, [r2]
mov r0, r4
bl UnpackData_Signed
NNN_Overwrite:
mov r3, #3 @ +3 per kill
add r3, r0
mov r2, #30 @ cap
cmp r3, r2
ble NNN_NoCap
mov r3, r2
NNN_NoCap:
mov r1, r5
ldr r2, =DebuffStatNumberOfBits_Link
ldr r2, [r2]
mov r0, r4
bl PackData_Signed
pop {r4-r7}
pop {r0}
bx r0
.ltorg
