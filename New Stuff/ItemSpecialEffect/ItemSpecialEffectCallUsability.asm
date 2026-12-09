.thumb 

.macro blh to, reg=r3
  ldr \reg, \to
  mov lr, \reg
  .short 0xf800
.endm


.equ gActionData, 0x203A958
.equ CurrentUnit, 0x3004E50
.equ CheckEventId,0x8083da8
.equ GetItemAttributes, 0x0801756C

push {r4, lr} 

ldr r3, =CurrentUnit 
ldr r3, [r3]
ldr r1, =gActionData 
ldrb r2, [r1, #0x12] @ inventory slot # 
lsl r2, #1 @ 2 bytes per inv slot 
add r2, #0x1E 
add r2, r3 @ unit ram address of actual item to load 
mov r4, r2 @ keep the item address 
ldrb r0, [r2] @ item id 

mov r1, r3 @ unit 

ldr r3, ItemSpecialEffectUsability
mov lr, r3 
.short 0xF800 @ r0 = 1 (usable) or 3 (not shown), r1 = table entry (must be kept for the caller)

@ grey the command out (return 2) when the item has 0 uses left, unless the item is unbreakable
cmp r0, #1 
bne Done
ldrb r2, [r4, #1] @ uses 
cmp r2, #0 
bne Done
push {r1} 
ldrh r0, [r4] @ item (id and uses) 
ldr r3, =GetItemAttributes 
mov lr, r3 
.short 0xF800 
mov r2, #8 @ IA_UNBREAKABLE 
and r0, r2 
pop {r1} 
cmp r0, #0 
bne Unbreakable 
mov r0, #2 @ 2 = greyed out 
b Done
Unbreakable:
mov r0, #1 

Done:
pop {r4} 
pop {r2} 
bx r2


.align
.ltorg

ItemSpecialEffectUsability:

