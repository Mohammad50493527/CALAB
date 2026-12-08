# Memory map: 
#   0x100 (256) -> LEDs          (store) 
#   0x200 (512) -> Switches      (load) 
#   0x300 (768) -> Reset button  (load) 
# Registers: 
#   s0 = LED address      s1 = switch address   s2 = reset address 
#   s3 = FSM state (0 = input-waiting, 1 = countdown) 
#   s4 = captured switch value 
#  
        .text 
        .globl _start 
 
_start: 
        addi sp, zero, 240        # stack pointer 
        addi s0, zero, 256        # LED address 
        addi s1, zero, 512        # switch address 
        addi s2, zero, 768        # reset button address 
 
reset_fsm: 
        sw   zero, 0(s0)          # LEDs = 0 
        addi s3, zero, 0          # state = input-waiting 
        addi s4, zero, 0          # captured value = 0 
 
main_loop: 
        lw   t0, 0(s2)            # read reset button 
        bne  t0, zero, reset_fsm  # reset pressed -> back to waiting 
        beq  s3, zero, wait_input # state 0 -> input-waiting 
        jal  zero, run_count      # state 1 -> countdown 
 
wait_input: 
        lw   s4, 0(s1)            # read switches 
        beq  s4, zero, main_loop  # still zero -> keep waiting 
        sw   s4, 0(s0)            # show captured value on LEDs 
        addi s3, zero, 1          # move to countdown state 
        jal  zero, main_loop 
 
run_count: 
        addi a0, s4, 0            # argument = initial count 
        jal  ra, countdown        # call subroutine 
        jal  zero, reset_fsm      # finished (or reset) -> waiting state 
 
# Returns a0 = 0 when count finished, a0 = 1 if reset was detected 
countdown: 
        addi sp, sp, -16          # allocate stack frame 
        sw   ra, 12(sp)           # save return address 
        sw   s5, 8(sp)            # save s5 
        addi s5, a0, 0            # s5 = counter 
count_loop: 
        sw   s5, 0(s0)            # display current count on LEDs 
        beq  s5, zero, count_done # counter reached zero 
        jal  ra, delay            # wait (also polls reset) 
        bne  a0, zero, count_exit # a0 = 1 -> reset detected 
        addi s5, s5, -1           # decrement counter 
        jal  zero, count_loop 
 
count_done: 
        addi a0, zero, 0          # normal completion 
count_exit: 
        lw   ra, 12(sp)           # restore return address 
        lw   s5, 8(sp)            # restore s5 
        addi sp, sp, 16           # free stack frame 
        jalr zero, 0(ra)          # return 
 
# Returns a0 = 0 normally, a0 = 1 if reset pressed during delay 
delay: 
        addi sp, sp, -16 
        sw   s6, 12(sp)           # save s6 
        sw   s7, 8(sp)            # save s7 
        addi s6, zero, 1000       # outer loop count 
 
delay_outer: 
        addi s7, zero, 1250       # inner loop count 
 
delay_inner: 
        lw   t0, 0(s2)            # poll reset button 
        bne  t0, zero, delay_rst  # reset pressed -> abort delay 
        addi s7, s7, -1 
        bne  s7, zero, delay_inner 
        addi s6, s6, -1 
        bne  s6, zero, delay_outer 
        addi a0, zero, 0          # delay finished normally 
        jal  zero, delay_end 
 
delay_rst: 
        addi a0, zero, 1          # signal reset 
 
delay_end: 
        lw   s6, 12(sp)           # restore s6 
        lw   s7, 8(sp)            # restore s7 
        addi sp, sp, 16 
        jalr zero, 0(ra)          # return        
