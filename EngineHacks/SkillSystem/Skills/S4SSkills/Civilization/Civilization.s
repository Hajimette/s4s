.equ CivilizationID, SkillTester+4
.equ NullifyID, CivilizationID+4

.thumb

push {r4-r7,lr}
mov r4, r0 
mov r5, r1 

mov r0, #6
b Exit

ldr r0, [r5, #4]
cmp r0, #0
beq RetFalse


mov r1, #0x50
ldrh r1, [r0, r1] 
mov r2, #0x10
tst r1, r2
bne RetFalse


mov r0, r5
ldr r1, NullifyID
ldr r3, SkillTester
mov lr, r3
.short 0xf800
cmp r0, #0
bne RetFalse


ldrb r0, [r4, #0x0B]
mov r1, #0xC0
and r0, r1
add r0, #1
mov r6, r0

ScanLoop:
ldrb r1, [r4, #0x0B] 
cmp r1, r6 
beq ScanNext 

mov r0, r6
ldr r3, GetUnitPtr
mov lr, r3
.short 0xf800 
cmp r0, #0
beq ScanNext
ldr r1, [r0] 
cmp r1, #0
beq ScanNext

@skip dead / not deployed units
ldr r1, [r0, #0x0C]
mov r2, #0x0C
tst r1, r2
bne ScanNext

@distance = |dx| + |dy|
ldrb r1, [r0, #0x10]
ldrb r2, [r4, #0x10]
sub r1, r1, r2
asr r3, r1, #31
eor r1, r3
sub r1, r1, r3
mov r7, r1
ldrb r1, [r0, #0x11]
ldrb r2, [r4, #0x11]
sub r1, r1, r2
asr r3, r1, #31
eor r1, r3
sub r1, r1, r3
add r1, r7
cmp r1, #2 @range
bgt ScanNext


ldr r1, CivilizationID
ldr r3, SkillTester
mov lr, r3
.short 0xf800
cmp r0, #0
bne RetTrue

ScanNext:
add r6, #1
mov r1, #0x3F
tst r6, r1
bne ScanLoop

RetFalse:
mov r0, #0
b Exit

RetTrue:
mov r0, #6 

Exit:
pop {r4-r7}
pop {r1}
bx r1

.align 2
.ltorg

GetUnitPtr:
.word 0x08019430 

SkillTester:
@POIN SkillTester
@WORD CivilizationID
@WORD NullifyID

