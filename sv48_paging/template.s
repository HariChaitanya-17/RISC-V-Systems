.section .text
.global main

main:
    # Write code here to jump to supervisor mode 
    li t0, -1
    li t1, 0x1F
    csrw pmpaddr0, t0
    csrw pmpcfg0, t1

    la t0, supervisor  
    csrw mepc, t0  
    li t1, 0x1800  
    csrc mstatus, t1   
    li t1, 0x0800    
    csrs mstatus, t1   
    mret               

supervisor: 
################ Initialize your page tables here ################
    li t0, 0x94003000
    li t1, 0x94004000
    srli t1, t1, 2
    ori t1, t1, 0x1    # Valid bit
    sd t1, 0(t0)

    li t0, 0x94004000
    # Entry 0 for User path (VA 0x0)
    li t1, 0x94005000     
    srli t1, t1, 2
    ori t1, t1, 0x1
    sd t1, 0(t0)          

    li t1, 0x94007000     
    srli t1, t1, 2
    ori t1, t1, 0x1
    sd t1, 16(t0)         

    li t0, 0x94005000
    li t1, 0x94006000
    srli t1, t1, 2
    ori t1, t1, 0x1
    sd t1, 0(t0)

    li t0, 0x94007000
    li t1, 0x94008000
    srli t1, t1, 2
    ori t1, t1, 0x1
    li t2, 1280          
    add t2, t2, t0
    sd t1, 0(t2)

    li t0, 0x94006000
    li t1, 0x94001000
    srli t1, t1, 2
    ori t1, t1, 0xdf      
    sd t1, 0(t0)          

    li t1, 0x94002000
    srli t1, t1, 2
    ori t1, t1, 0xdf
    sd t1, 8(t0)          

    li t0, 0x94008000
    li t1, 0x94000000     
    srli t1, t1, 2
    ori t1, t1, 0xcb      
    sd t1, 0(t0)
####################################################################

    # Prepare a jump to user mode
    li t0, 0x100
    csrc sstatus, t0      

    li t0, 0x94003000
    srli t0, t0, 12
    li t1, 9
    slli t1, t1, 60
    or t0, t0, t1
    la t1, satp_config
    sd t0, 0(t1)

################ DO NOT MODIFY THESE INSTRUCTIONS ################
    la t1, satp_config 
    ld t2, 0(t1)
    sfence.vma zero, zero
    csrrw zero, satp, t2
    sfence.vma zero, zero

    li t4, 0              
    csrrw zero, sepc, t4
    sret
#################################################################### 

.balign 4096
user_code:
# Write user code here that does the following:
    # 1. Initialize four variables var1 , var2 , var3 , var4 in the data section with values 1 , 2 , 3 , 4.
    # 2. The user_code must load these variables into t1 , t2 , t3 , t4 registers 
    li a0, 0x1000         
    lw t1, 0(a0)          
    lw t2, 4(a0)          
    lw t3, 8(a0)          
    lw t4, 12(a0)        
loop:
    j loop
# Don't forget to align the data section and user_code propely.

.section .data 
.balign 4096
var1: .word 1
var2: .word 2
var3: .word 3
var4: .word 4

satp_config: .dword 0
# Set appropriate value for satp here.
