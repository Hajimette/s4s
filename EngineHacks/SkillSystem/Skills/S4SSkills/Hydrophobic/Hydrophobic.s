.thumb

.type HydrophobicMov, %function
.global HydrophobicMov

HydrophobicMov:
push {r4-r7, lr}
mov r4, r0 


mov r0, r4
ldr r1, =DebuffStatBitOffset_Spd @ bit offset
ldr r1, [r1]
ldr r2, =HydrophobicSpdAmount_Link
ldr r2, [r2]
bl HydrophobicApplyBuff

@ Mov buff
mov r0, r4
ldr r1, =DebuffStatBitOffset_Mov @ bit offset
ldr r1, [r1]
ldr r2, =HydrophobicMovAmount_Link
ldr r2, [r2]
bl HydrophobicApplyBuff


mov r0, r4 
mov r1, #0x44 
mov r2, #0 
bl StartBuffFx

pop {r4-r7}
pop {r0}
bx r0
.ltorg


HydrophobicApplyBuff:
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
bgt ApplyDone_Hydro
cmp r0, #0
bge ApplyUse_Hydro
add r6, r0 
ApplyUse_Hydro:
mov r0, r7 @ debuff entry
mov r1, r5 @ bit offset
ldr r2, =DebuffStatNumberOfBits_Link
ldr r2, [r2]
mov r3, r6 @ value
bl PackData_Signed
ApplyDone_Hydro: 

pop {r4-r7}
pop {r0}
bx r0
.ltorg


.global IsHydrophobicApplicable
.type IsHydrophobicApplicable, %function

IsHydrophobicApplicable:
push {r4-r7, lr}
mov r4, r0 @ unit


ldr r0, =0x0202BD05 
ldrb r0, [r0]
cmp r0, #4
beq HydroTrue


mov r6, #0
sub r6, #4 @dy = -4
HydroRowLoop:
asr r0, r6, #31
mov r1, r6
eor r1, r0
sub r1, r1, r0 
mov r5, #4
sub r5, r5, r1 
mov r7, #0
sub r7, r7, r5 
HydroColLoop:
ldrb r0, [r4, #0x10]
add r0, r0, r7 @x to check
ldrb r1, [r4, #0x11]
add r1, r1, r6 @y to check
ldr r2, =0x0202E4D4 
ldrh r3, [r2]
cmp r0, r3
bhs HydroNextCol 
ldrh r3, [r2, #2]
cmp r1, r3
bhs HydroNextCol
ldr r2, =0x0202E4DC 
ldr r2, [r2] 
lsl r1, r1, #2
add r2, r2, r1
ldr r2, [r2] @this row
ldrb r0, [r2, r0] @terrain ID
cmp r0, #0x15 @Sea
beq HydroTrue
cmp r0, #0x16 @Lake
beq HydroTrue
cmp r0, #0x10 @River
beq HydroTrue
cmp r0, #0x3C @Water
beq HydroTrue
HydroNextCol:
add r7, #1
cmp r7, r5
ble HydroColLoop
add r6, #1
cmp r6, #4
ble HydroRowLoop

mov r0, #0 
b HydroExit

HydroTrue:
mov r0, #1

HydroExit:
pop {r4-r7}
pop {r1}
bx r1
.ltorg
