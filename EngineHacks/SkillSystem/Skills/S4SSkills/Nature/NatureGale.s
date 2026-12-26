@Nature, part 2 of 2: move again after defeating an enemy while standing on forest.
@This is galeforce.s plus a terrain check. Post-battle loop skill, same inputs as Galeforce:
@r4 = unit being checked, r5 = the other unit, r6 = action struct.
@checkgaleforce.s (the Canto/Galeforce hook) needs no changes: this sets the same state bits Galeforce does.

.equ ForestGaleID, SkillTester+4
.equ NatureEvent, ForestGaleID+4
.equ NatureTerrainListPtr, NatureEvent+4

.thumb
push	{lr}
@check if dead
ldrb	r0, [r4,#0x13]
cmp	r0, #0x00
beq	End

ldrb    r0, [r5,#0x13]
cmp    r0, #0x00
bne    End

@check if attacked this turn
ldrb 	r0, [r6,#0x11]	@action taken this turn
cmp	r0, #0x2 @attack
bne	End
ldrb 	r0, [r6,#0x0C]	@allegiance byte of the current character taking action
ldrb	r1, [r4,#0x0B]	@allegiance byte of the character we are checking
cmp	r0, r1		@check if same character
bne	End

@check if already galeforced this turn (shared with Galeforce, so only one of them per turn)
ldr	r0, [r4,#0x0C]	@status bitfield
mov	r1, #0x04
lsl	r1, #0x08
and	r0, r1
cmp	r0, #0x00
bne	End

@check for skill
mov	r0, r4
ldr	r1, ForestGaleID
ldr	r3, SkillTester
mov	lr, r3
.short	0xf800
cmp	r0,#0x00
beq	End

@is the unit standing on a forest tile?
ldrb	r0, [r4,#0x10]	@x
ldrb	r1, [r4,#0x11]	@y
ldr	r2, =0x0202E4D4	@map size (width, height halfwords)
ldrh	r3, [r2]
cmp	r0, r3
bhs	End
ldrh	r3, [r2,#2]
cmp	r1, r3
bhs	End
ldr	r2, =0x0202E4DC	@terrain map
ldr	r2, [r2]	@table of row pointers
lsl	r1, r1, #2
add	r2, r2, r1
ldr	r2, [r2]	@this row
ldrb	r0, [r2,r0]	@terrain ID under the unit
ldr	r1, NatureTerrainListPtr
ForestLoop:
ldrb	r2, [r1]
cmp	r2, #0x00
beq	End		@end of the list: not a forest tile
cmp	r2, r0
beq	OnForest
add	r1, #0x01
b	ForestLoop
OnForest:

@if killed enemy, unset 0x2 and 0x40, set 0x400, write to status
ldr	r0, [r4,#0x0C]	@status bitfield
mov	r1, #0x42
mvn	r1, r1
and	r0, r1		@unset bits 0x42
mov	r1, #0x04
lsl	r1, #0x08
orr	r0, r1
str	r0, [r4,#0x0C]

@add unit to the AI list so enemies act twice
ldr	r0,=#0x203AA03
ldrb	r1, [r4,#0x0B]	@allegiance byte of the character we are checking
AddAILoop:
add	r0, #0x01
ldrb	r2, [r0]
cmp	r2, #0x00
bne	AddAILoop
strb	r1, [r0]
add	r0, #0x01
strb	r2, [r0]

Event:
ldr	r0,=#0x800D07C		@event engine thingy
mov	lr, r0
ldr	r0, NatureEvent		@same "play some sound effects" event Galeforce uses
mov	r1, #0x01		@0x01 = wait for events
.short	0xF800

End:
pop	{r0}
bx	r0
.ltorg
.align
SkillTester:
@POIN SkillTester
@WORD ForestGaleID
@POIN GaleforceEvent
@POIN NatureTerrainList

