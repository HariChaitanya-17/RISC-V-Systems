.section .text.init
.global _start
_start:
# 1. Initialize Stack Pointer (sp)
    la x2,_stack_top
# 2. Setup Trap Vectors (mtvec)
    la t1,mtrap_handler
    csrw mtvec,t1
# 3. Prepare transition to User Mode (mstatus and mepc)
    la t1,ucode
    csrw mepc,t1
    li t1,0x1800
    csrrc x0,mstatus,t1
# 4. Execute mret to jump to ucode

    mret
.section .text
.align 4
mtrap_handler:
# --- Context Saving ---
# Save registers used in ucode. In the ideal case should save all registers.
    addi sp,sp,-32
    lw t0,0(sp)
    lw t1,4(sp)
    lw t2,8(sp)
    lw t3,12(sp)
    lw t4,16(sp)
    lw t5,20(sp)
    lw t6,24(sp)
# --- Decode mcause ---

    csrrs t1,mcause,x0
# Implement logic to handle causes 2, 3, 4, 5, 8
    li t0,2
    beq t1,t0,illegal_in
    li t0,3
    beq t1,t0,breakpoint
    li t0,4
    beq t1,t0,load_misaligned
    li t0,5
    beq t1,t0,load_acc_fault
    li t0,8
    beq t1,t0,u_mode_ecall
    illegal_in:
        csrrs s9,mtval,x0
        csrrs t3,mepc,x0
        addi t3,t3,4
        csrw mepc,t3
        j end
    breakpoint:
        li a0,0xBEEF
        csrrs t3,mepc,x0
        addi t3,t3,2
        csrw mepc,t3
        j end
    load_misaligned:
        csrrs s10,mtval,x0
        csrrs t3,mepc,x0
        addi t3,t3,4
        csrw mepc,t3
        j end
    load_acc_fault:
        csrrs s11,mtval,x0
        csrrs t3,mepc,x0
        addi t3,t3,4
        csrw mepc,t3
        j end
    u_mode_ecall:
        li a0,0xFEED
        csrrs t3,mepc,x0
        addi t3,t3,4
        csrw mepc,t3
    end:

# --- Context Restoration ---
    lw t0,0(sp)
    lw t1,4(sp)
    lw t2,8(sp)
    lw t3,12(sp)
    lw t4,16(sp)
    lw t5,20(sp)
    lw t6,24(sp)
    addi sp,sp,32
mret

ucode:
    # --- Sequence of Exception Tests ---
    li t0, 8 
    csrrs x0, mhartid, t0 
    ebreak
    li t0, 8000001; ld t0, 0(t0)
    li t0, 0x0; ld t1, 0(t0)

    ecall
    # Trigger exceptions one after another to test your handler logic
    j ucode

.section .bss
.align 16
_stack_low:
.space 4096
_stack_top:
