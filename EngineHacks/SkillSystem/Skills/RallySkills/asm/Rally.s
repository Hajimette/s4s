
	.thumb
.macro blh to, reg=r3
  ldr \reg, =\to
  mov lr, \reg
  .short 0xf800
.endm

	RALLY_EFFECT_RANGE = 3
	RALLY_MAX_USES = 3          @ max uses of the Rally command per unit per chapter (1 to 3, counter is 2 bits)
	RALLY_USES_BIT_OFFSET = 62  @ spare bits 62-63 of the unit's debuff entry

.global BuffAnim_ASMC
.type BuffAnim_ASMC, %function 
BuffAnim_ASMC:
push {r4-r5, lr} 
ldr r4, =MemorySlot 
ldr r0, [r4, #4*1] 
blh GetUnitByEventParameter 
mov r5, r0 
bl IsUnitOnField 
cmp r0, #0 
beq Break_ASMC
mov r0, r5 @ unit 
mov r1, #1 
ldr r3, [r4, #4*3]  
lsl r2, r1, #9 
lsl r1, r3  
cmp r1, r2 
bge Break_ASMC 
ldr r2, [r4, #4*4] 
bl StartBuffFx

Break_ASMC: 
pop {r4-r5} 
pop {r0} 
bx r0 
.ltorg 

.equ MemorySlot, 0x30004B8
.equ GetUnitByEventParameter, 0x0800BC50
	GetUnit = 0x08019430|1
	StartProc = 0x08002C7C|1
	FindProc = 0x08002E9C|1
	EndProc = 0x08002D6C|1

	gActiveUnit = 0x03004E50
	gActionData = 0x0203A958

	.type   RallyCommandUsability, function
	.global RallyCommandUsability

	.type   RallyCommandSwitchIn, function
	.global RallyCommandSwitchIn

	.type   RallyCommandEffect, function
	.global RallyCommandEffect

	.type   RallyCommandSwitchOut, function
	.global RallyCommandSwitchOut

	.type   GetUnitRallyBits, function
	.global GetUnitRallyBits

	.type   ForEachRalliedUnit, function
	.global ForEachRalliedUnit

	.type RallyAuraCheck, function

.global BuffFx_ASMC
.type BuffFx_ASMC, %function 
BuffFx_ASMC: 
push {r4, lr} 
ldr r0, =MemorySlot 
ldr r0, [r0, #4] @ slot 1 as unit 
blh GetUnitByEventParameter 
mov r4, r0 
bl IsUnitOnField 
cmp r0, #0 
beq Exit_StrBuffFx 
ldr r3, =MemorySlot 
ldr r1, [r3, #4*3]  
ldr r2, [r3, #4*4]  
mov r3, #2 
lsl r3, #8 @ 0x200 
cmp r1, r3 
bge Exit_StrBuffFx  
mov r0, r4 
bl StartBuffFx 

Exit_StrBuffFx: 
pop {r4} 
pop {r0} 
bx r0 
.ltorg 


RallyCommandUsability:
	push {lr}

	ldr r0, =gActiveUnit
	ldr r0, [r0] 


	ldr r1, [r0, #0x0C]
	mov r2, #0x40

	tst r1, r2
	bne RallyCommandUsability.no


	bl GetUnitRallyBits

	cmp r0, #0
	beq RallyCommandUsability.no

	
	ldr r0, =gActiveUnit
	ldr r0, [r0]
	bl GetUnitDebuffEntry
	mov r1, #RALLY_USES_BIT_OFFSET
	mov r2, #2
	bl UnpackData
	cmp r0, #RALLY_MAX_USES
	bge RallyCommandUsability.exhausted

	
	bl RallyAuraCheck

	
	cmp r0, #0
	beq RallyCommandUsability.no

	mov r0, #1 
	b RallyCommandUsability.end

RallyCommandUsability.no:
	mov r0, #3 
	b RallyCommandUsability.end

RallyCommandUsability.exhausted:
	mov r0, #2 @ return 2 (command greyed out)
	b RallyCommandUsability.end

RallyCommandUsability.end:
	pop {r1}
	bx r1

	.pool
	.align

RallyCommandEffect:
	push {lr}

	@ Refuse to run if this unit has no Rally uses left this chapter, even if the command was selectable
	ldr r0, =gActiveUnit
	ldr r0, [r0]
	bl GetUnitDebuffEntry
	mov r1, #RALLY_USES_BIT_OFFSET
	mov r2, #2
	bl UnpackData
	cmp r0, #RALLY_MAX_USES
	blt RallyCommandEffect.allowed
	mov r0, #0x08 
	b RallyCommandEffect.return

RallyCommandEffect.allowed:
	ldr r0, =gActiveUnit
	ldr r0, [r0] 

	bl GetUnitRallyBits

	mov r1, r0 

	adr r0, RallyCommandEffect_apply
	add r0, #1 
	ldr r2, =gActiveUnit
	ldr r2, [r2] 
	bl ForEachRalliedUnit

	bl RallyIncrementUses

	ldr r3, =StartRallyFx
	bl  BXR3

	ldr  r0, =gActionData
	mov  r1, #1
	strb r1, [r0, #0x11]

	mov r0, #0x17

RallyCommandEffect.return:
	pop {r1}
	bx r1
	
.equ ProcFind, 0x8002E9C
.ltorg 

RallyIncrementUses:
	push {r4, lr}
	ldr r0, =gActiveUnit
	ldr r0, [r0]
	bl GetUnitDebuffEntry
	mov r4, r0 
	mov r1, #RALLY_USES_BIT_OFFSET
	mov r2, #2
	bl UnpackData
	add r3, r0, #1 
	cmp r3, #3
	ble RallyIncrementUses.store
	mov r3, #3
RallyIncrementUses.store:
	mov r0, r4
	mov r1, #RALLY_USES_BIT_OFFSET
	mov r2, #2
	bl PackData
	pop {r4}
	pop {r0}
	bx r0

	.pool
	.align

.global RallyCommandEffect_NoneActive
.type RallyCommandEffect_NoneActive, %function 
RallyCommandEffect_NoneActive:
	push {r4-r5, lr}
	mov r4, r0 
	mov r5, r1 


	adr r0, RallyCommandEffect_apply
	add r0, #1 @ arg r0 = function
	mov r2, r4 @ unit 
	mov r1, #RALLY_EFFECT_RANGE
	bl ForEachRalliedUnit_NoneActive

	ldr r0, =BuffFxProc
	blh ProcFind 
	cmp r0, #0 
	beq NewProc 
	
	str r4, [r0, #0x30] 
	str r5, [r0, #0x34] 
	bl BuffFx_OnInit 
	
	b ExitRallyCommandEffect_NoneActive
	
	NewProc: 
	mov r0, r4 
	mov r1, r5 
	mov r2, #RALLY_EFFECT_RANGE 
	ldr r3, =StartBuffFx
	bl  BXR3

	ExitRallyCommandEffect_NoneActive: 
	mov r0, #0x17
	pop {r4-r5} 
	pop {r1}
	bx r1

	.align
.global RallyCommandEffect_apply
.type RallyCommandEffect_apply, %function 
RallyCommandEffect_apply:
	@ args: r0 = unit, r1 = rally bits

	push {r4-r5,lr}
	mov r4,r1

	bl GetUnitDebuffEntry
	mov r5, r0 
	ldr r1, =RalliesOffset_Link
	ldr r1, [r1] 
	ldr r2, =RalliesNumberOfBits_Link
	ldr r2, [r2] 
	bl UnpackData 
	mov r3, r0  
	mov r0, r5  
	ldr r1, =RalliesOffset_Link
	ldr r1, [r1] 
	ldr r2, =RalliesNumberOfBits_Link
	ldr r2, [r2] 
	orr r3, r4 
	bl PackData 
	pop {r4-r5}
	pop {r0}
	bx r0

	.pool
	.align

RallyCommandSwitchIn:
	push {lr}

	
	ldr r3, =StartProc

	ldr r0, =RallyPreviewFxProc
	mov r1, #3

	bl  BXR3

	mov r0, #0 
	pop {r1}
	bx r1

	.pool
	.align

RallyCommandSwitchOut:
	push {lr}

	
	ldr r0, =RallyPreviewFxProc

	ldr r3, =FindProc
	bl  BXR3

	ldr r3, =EndProc
	bl BXR3

	mov r0, #0 
	pop {r1}
	bx r1

	.pool
	.align

GetUnitRallyBits:
	
	push {r4-r7, lr}

	mov r4, r0 
	ldr r7, =RallySkillList 
	mov r5, #0 
	mov r6, #0 

GetUnitRallyBits.lop:
	ldrb r1, [r7]

	cmp r1, #0
	beq GetUnitRallyBits.end

	mov r0, r4 

	ldr r3, =SkillTester
	mov lr, r3
	.short 0xF800

	cmp r0, #0
	beq GetUnitRallyBits.continue

	
	mov r0, #1
	lsl r0, r6
	orr r5, r0

GetUnitRallyBits.continue:
	add r7, #1
	add r6, #1

	b GetUnitRallyBits.lop

GetUnitRallyBits.end:
	mov r0, r5

	pop {r4-r7}

	pop {r1}
	bx r1

	.align
	.pool

RallyAuraCheck:
	ldr r0, =GetUnitsInRange
	mov ip, r0

	ldr r0, =gActiveUnit
	ldr r0, [r0]                @ arg r0 = unit
	mov r1, #0                  @ arg r1= check type
	mov r2, #RALLY_EFFECT_RANGE @ arg r2 = range

	bx  ip @ jump (it will return to wherever this was called)

	.pool
	.align
	
RallyAuraCheck_NoneActive:
	ldr r0, =GetUnitsInRange
	mov ip, r0

	mov r0, r2 					
	mov r2, r1 					
	mov r1, #0                  


	bx  ip 
	.pool
	.align

.global ForEachRalliedUnit_NoneActive
.type ForEachRalliedUnit_NoneActive, %function 
ForEachRalliedUnit_NoneActive:
	

	push {r0-r1, r4-r5, lr} @ note: [sp] = function, [sp+4] = second argument
	mov r5, r2 
	bl RallyAuraCheck_NoneActive
	cmp r0, #0 
	beq ForEachRalliedUnit.end
	b NextPart

ForEachRalliedUnit:
	

	push {r0-r1, r4-r5, lr} 
	mov r5, r2 
	bl RallyAuraCheck

	NextPart: 
	mov r4, r0

ForEachRalliedUnit.lop:
	ldrb r0, [r4]

	cmp r0, #0
	beq ForEachRalliedUnit.end

	

	ldr r3, =GetUnit
	bl  BXR3

	

	ldr r3, [sp]
	
	
	ldr r1, [sp, #4] @ arg r1 = extra data
	bl BXR3

	add r4, #1

	b ForEachRalliedUnit.lop

ForEachRalliedUnit.end:
	pop {r1-r2, r4-r5}

	pop {r1}
	bx r1

	.pool
	.align

	.type RallyPreviewFx_OnInit, function
	.type RallyPreviewFx_OnLoop, function
	.type RallyPreviewFx_OnEnd,  function

RallyPreviewFxProc:
	.word 1, RallyPreviewFxProc.name

	.word 2, RallyPreviewFx_OnInit
	.word 4, RallyPreviewFx_OnEnd
	.word 3, RallyPreviewFx_OnLoop

	.word 0, 0

RallyPreviewFxProc.name:
	.asciz "Rally Preview Fx"

	.align

RallyPreviewFx_OnInit:
	push {lr}

	mov r1, #0 @ timer (unneeded?)
	str r1, [r0, #0x2C]



	ldr r3, =StartMapAuraFx
	bl  BXR3

	ldr r0, =AddMapAuraFxUnit 
	ldr r2, =gActiveUnit
	ldr r2, [r2] 
	bl ForEachRalliedUnit

	

	ldr r3, =SetMapAuraFxPalette

	ldr r0, =gRallyPreviewPalette 
	bl BXR3

	bl RallyPreviewFx_OnLoop

	pop {r1}
	bx r1

	.pool
	.align

RallyPreviewFx_OnLoop:
	ldr r1, [r0, #0x2C]
	add r1, #1
	str r1, [r0, #0x2C]

	mov r0, #31
	and r0, r1 

	lsr r0, #1 

	cmp r0, #8
	ble 1f

	mov r1, #0x10
	sub r0, r1, r0

1:
	cmp r0, #6
	bge 1f

	cmp r0, #2
	blt 2f

	sub r0, #2
	b 0f

2:
	mov r0, #0
	b 0f

1:
	mov r0, #4

0:
	ldr r3, =SetMapAuraFxBlend
	bx r3

	.pool
	.align

RallyPreviewFx_OnEnd:
	ldr r3, =EndMapAuraFx

BXR3:
	bx r3
