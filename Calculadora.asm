# Primeira questão 22:12
.data
    msg_input:      .asciiz "\nDigite um numero inteiro positivo (Base 10): "
    
    title_bin:      .asciiz "\n\n--- Conversao para Base 2 (Binario) ---\n"
    title_oct:      .asciiz "\n\n--- Conversao para Base 8 (Octal) ---\n"
    title_hex:      .asciiz "\n\n--- Conversao para Base 16 (Hex) ---\n"
    title_bcd:      .asciiz "\n\n--- Conversao para BCD ---\n"
    
    str_div:        .asciiz " / "
    str_igual:         .asciiz " = "
    str_resto:        .asciiz " [Resto: "
    str_final_resto:      .asciiz "]\n"
    str_final:      .asciiz "Resultado Final: "
    str_seta:      .asciiz " -> "
    str_espaco:      .asciiz " "

    hex_digits:     .byte '0','1','2','3','4','5','6','7','8','9','A','B','C','D','E','F'

.text
.globl main

main:
    li $v0, 4               
    la $a0, msg_input
    syscall

    li $v0, 5              
    syscall
    move $s0, $v0           

    li $v0, 4
    la $a0, title_bin
    syscall
    
    move $a0, $s0           
    li $a1, 2               
    jal convert_base_didactic

    li $v0, 4
    la $a0, title_oct
    syscall
    
    move $a0, $s0
    li $a1, 8
    jal convert_base_didactic

    li $v0, 4
    la $a0, title_hex
    syscall
    
    move $a0, $s0
    li $a1, 16
    jal convert_base_didactic

    li $v0, 4
    la $a0, title_bcd
    syscall
    
    move $a0, $s0
    jal convert_bcd_didactic

    li $v0, 10             
    syscall

convert_base_didactic:
    addi $sp, $sp, -16
    sw $ra, 0($sp)
    sw $s1, 4($sp)          
    sw $s2, 8($sp)         
    sw $s3, 12($sp)         

    move $s1, $a0
    move $s2, $a1
    li $s3, 0               

loop_div:

    div $s1, $s2
    mflo $t0                
    mfhi $t1                
    
    move $a0, $s1           
    li $v0, 1
    syscall

    la $a0, str_div         
    li $v0, 4
    syscall

    move $a0, $s2           
    li $v0, 1
    syscall

    la $a0, str_igual          
    li $v0, 4
    syscall

    move $a0, $t0           
    li $v0, 1
    syscall

    la $a0, str_resto       
    li $v0, 4
    syscall
  
    move $a0, $t1
    jal print_hex_digit
    
    la $a0, str_final_resto      
    li $v0, 4
    syscall

    addi $sp, $sp, -4       
    sw $t1, 0($sp)          
    addi $s3, $s3, 1       

    move $s1, $t0           
    bnez $s1, loop_div      

    la $a0, str_final
    li $v0, 4
    syscall

print_stack_loop:
    lw $a0, 0($sp)          
    addi $sp, $sp, 4       
    
    jal print_hex_digit     

    addi $s3, $s3, -1
    bnez $s3, print_stack_loop
    
    jr_end:
    lw $s3, 12($sp)
    lw $s2, 8($sp)
    lw $s1, 4($sp)
    lw $ra, 0($sp)
    addi $sp, $sp, 16
    jr $ra

convert_bcd_didactic:
    addi $sp, $sp, -12
    sw $ra, 0($sp)
    sw $s1, 4($sp)
    sw $s2, 8($sp)          

    move $s1, $a0
    li $s2, 0
    li $t9, 10              

bcd_split_loop:
    div $s1, $t9
    mflo $s1                
    mfhi $t0                
    
    addi $sp, $sp, -4
    sw $t0, 0($sp)          
    addi $s2, $s2, 1
    
    bnez $s1, bcd_split_loop

    la $a0, str_final
    li $v0, 4
    syscall

bcd_print_loop:
    lw $t0, 0($sp)         
    addi $sp, $sp, 4

    move $a0, $t0
    li $v0, 1
    syscall
    la $a0, str_seta
    li $v0, 4
    syscall

    move $a0, $t0
    jal print_nibble_bin

    la $a0, str_espaco     
    li $v0, 4
    syscall

    addi $s2, $s2, -1
    bnez $s2, bcd_print_loop

    lw $s2, 8($sp)
    lw $s1, 4($sp)
    lw $ra, 0($sp)
    addi $sp, $sp, 12
    jr $ra

print_nibble_bin:
    addi $sp, $sp, -8
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    
    move $s0, $a0           
    li $t8, 3               

bit_loop:
    srlv $t1, $s0, $t8      
    andi $a0, $t1, 1        
    
    li $v0, 1               
    syscall

    addi $t8, $t8, -1
    bge $t8, $zero, bit_loop

    lw $s0, 4($sp)
    lw $ra, 0($sp)
    addi $sp, $sp, 8
    jr $ra

print_hex_digit:
    la $t5, hex_digits     
    add $t5, $t5, $a0       
    lb $a0, 0($t5)          
    
    li $v0, 11             
    syscall
    jr $ra