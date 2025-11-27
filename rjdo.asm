# Aluno: Rodrigo José Dantas de Oliveira
# Turma: A
# Email: rjdo@cesar.school
# 1 questão 26/11 22:12
# 2 questão 27/11 00:16
# 3 questão 27/11 19:33

.data
    menu_titulo:    .asciiz "\n======================================================\n  CALCULADORA \n======================================================\n"
    menu_opt1:      .asciiz "1 - Conversoes Base 10 (Binario, Octal, Hex, BCD)\n"
    menu_opt2:      .asciiz "2 - Complemento a 2 (16 bits com sinal)\n"
    menu_opt3:      .asciiz "3 - IEEE 754 (Float e Double)\n"
    menu_sair:      .asciiz "0 - Sair\n"
    menu_escolha:   .asciiz "\nEscolha uma opcao: "
    menu_invalido:  .asciiz "\n[ERRO] Opcao Invalida! Tente novamente.\n"

    msg_input:      .asciiz "\n[Q1] Digite um numero inteiro positivo (Base 10): "
    title_bin:      .asciiz "\n\n--- Conversao para Base 2 (Binario) ---\n"
    title_oct:      .asciiz "\n\n--- Conversao para Base 8 (Octal) ---\n"
    title_hex:      .asciiz "\n\n--- Conversao para Base 16 (Hex) ---\n"
    title_bcd:      .asciiz "\n\n--- Conversao para BCD ---\n"
    str_div:        .asciiz " / "
    str_igual:      .asciiz " = "
    str_resto:      .asciiz " [Resto: "
    str_final_resto:.asciiz "]\n"
    str_final:      .asciiz "Resultado Final: "
    str_seta:       .asciiz " -> "
    str_espaco:     .asciiz " "
    hex_digits:     .byte '0','1','2','3','4','5','6','7','8','9','A','B','C','D','E','F'

    separador:      .asciiz "\n------------------------------------------------------\n"
    msg_input_q2:   .asciiz "\n[Q2] Digite um inteiro COM SINAL (-32768 a 32767): "
    title_c2:       .asciiz "\n--- Conversao para 16 Bits (Complemento a 2) ---\n"
    msg_pos:        .asciiz "O numero e POSITIVO. Conversao direta (preenchimento com 0):\n"
    msg_neg:        .asciiz "O numero e NEGATIVO. Passo a passo do Complemento a 2:\n"
    msg_step1:      .asciiz "1. Valor Absoluto (Binario): "
    msg_step2:      .asciiz "\n2. Invertendo Bits (NOT):    "
    msg_step3:      .asciiz "\n3. Somando +1 (Final):       "
    pause_msg:      .asciiz "\n\nPressione Enter para voltar ao menu..."
    buffer_lixo:    .space 2

    msg_input_q3:   .asciiz "\n[Q3] Digite um numero REAL (ex: -12.5): "
    title_float:    .asciiz "\n--- Analise IEEE 754 Single Precision (Float - 32 bits) ---\n"
    title_double:   .asciiz "\n\n--- Analise IEEE 754 Double Precision (Double - 64 bits) ---\n"
    
    lbl_sinal:      .asciiz "\n[Sinal] (0=Pos, 1=Neg): "
    lbl_exp_vies:   .asciiz "\n[Expoente com Vies]   : "
    lbl_exp_real:   .asciiz "\n[Expoente Real/Sem Vies]: "
    lbl_fracao:     .asciiz "\n[Fracao/Mantissa]     : "
    lbl_bias_info_s:.asciiz " (Vies = 127)"
    lbl_bias_info_d:.asciiz " (Vies = 1023)"
    str_decimal:    .asciiz " (Decimal: "
    str_fecha:      .asciiz ")"

.text
.globl main

main:
    li $v0, 4
    la $a0, menu_titulo
    syscall
    
    la $a0, menu_opt1
    syscall
    
    la $a0, menu_opt2
    syscall
    
    la $a0, menu_opt3   
    syscall
    
    la $a0, menu_sair
    syscall
    
    la $a0, menu_escolha
    syscall

    li $v0, 5
    syscall
    move $t0, $v0            

    beq $t0, 1, execute_opcao_1
    beq $t0, 2, execute_opcao_2
    beq $t0, 3, execute_opcao_3  
    beq $t0, 0, sair_programa

    li $v0, 4
    la $a0, menu_invalido
    syscall
    j main                  

execute_opcao_1:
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

    j main  

execute_opcao_2:
    li $v0, 4
    la $a0, separador
    syscall

    li $v0, 4
    la $a0, msg_input_q2
    syscall

    li $v0, 5               
    syscall
    move $s4, $v0           

    li $v0, 4
    la $a0, title_c2
    syscall

    blt $s4, $zero, trata_negativo

trata_positivo:
    li $v0, 4
    la $a0, msg_pos
    syscall

    la $a0, str_final
    li $v0, 4
    syscall

    move $a0, $s4
    jal print_16bit_binary
    
    j main 

trata_negativo:
    li $v0, 4
    la $a0, msg_neg
    syscall

    sub $t0, $zero, $s4     
    
    li $v0, 4
    la $a0, msg_step1
    syscall
    
    move $a0, $t0
    jal print_16bit_binary  

    not $t1, $t0            
    andi $t1, $t1, 0xFFFF   
    
    li $v0, 4
    la $a0, msg_step2
    syscall
    
    move $a0, $t1
    jal print_16bit_binary

    addi $t2, $t1, 1        
    andi $t2, $t2, 0xFFFF   
    
    li $v0, 4
    la $a0, msg_step3
    syscall
    
    move $a0, $t2
    jal print_16bit_binary

    j main  

execute_opcao_3:
    li $v0, 4
    la $a0, separador
    syscall

    li $v0, 4
    la $a0, msg_input_q3
    syscall

    li $v0, 6       
    syscall

    li $v0, 4
    la $a0, title_float
    syscall

    mfc1 $s0, $f0   

    li $v0, 4
    la $a0, lbl_sinal
    syscall
    
    srl $a0, $s0, 31   
    li $v0, 1          
    syscall

    li $v0, 4
    la $a0, lbl_exp_vies
    syscall

    srl $t1, $s0, 23       
    andi $t1, $t1, 0xFF     

    move $a0, $t1
    li $a1, 8
    jal print_custom_bits_value 

    li $v0, 4
    la $a0, str_decimal
    syscall
    move $a0, $t1
    li $v0, 1
    syscall
    li $v0, 4
    la $a0, lbl_bias_info_s
    syscall
    li $v0, 4
    la $a0, str_fecha
    syscall

    li $v0, 4
    la $a0, lbl_exp_real
    syscall
    
    sub $a0, $t1, 127      
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, lbl_fracao
    syscall
    
    andi $t2, $s0, 0x7FFFFF
    move $a0, $t2
    li $a1, 23
    jal print_custom_bits_binary_only 

    li $v0, 4
    la $a0, title_double
    syscall

    cvt.d.s $f2, $f0 
 
    mfc1.d $t2, $f2  

    li $v0, 4
    la $a0, lbl_sinal
    syscall
    
    srl $a0, $t3, 31
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, lbl_exp_vies
    syscall

    srl $t4, $t3, 20        
    andi $t4, $t4, 0x7FF    
  
    move $a0, $t4
    li $a1, 11
    jal print_custom_bits_value

    li $v0, 4
    la $a0, str_decimal
    syscall
    move $a0, $t4
    li $v0, 1
    syscall
    li $v0, 4
    la $a0, lbl_bias_info_d
    syscall
    li $v0, 4
    la $a0, str_fecha
    syscall

    li $v0, 4
    la $a0, lbl_exp_real
    syscall
    
    sub $a0, $t4, 1023      
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, lbl_fracao
    syscall

    andi $t5, $t3, 0xFFFFF
    move $a0, $t5
    li $a1, 20
    jal print_custom_bits_binary_only

    move $a0, $t2
    li $a1, 32
    jal print_custom_bits_binary_only

    j main


sair_programa:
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

print_16bit_binary:
    addi $sp, $sp, -8
    sw $ra, 0($sp)
    sw $s0, 4($sp)

    move $s0, $a0            
    li $t8, 15              

p16_loop:
    srlv $t5, $s0, $t8      
    andi $a0, $t5, 1        
    
    li $v0, 1               
    syscall

    addi $t8, $t8, -1        
    bge $t8, $zero, p16_loop

    lw $s0, 4($sp)
    lw $ra, 0($sp)
    addi $sp, $sp, 8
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

print_custom_bits_value: 
    addi $sp, $sp, -12
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)

    move $s0, $a0
    move $s1, $a1
    addi $s1, $s1, -1 # ajusta loop (n-1 ate 0)

pcbv_loop:
    srlv $t1, $s0, $s1
    andi $a0, $t1, 1
    li $v0, 1
    syscall
    
    addi $s1, $s1, -1
    bge $s1, $zero, pcbv_loop

    lw $s1, 8($sp)
    lw $s0, 4($sp)
    lw $ra, 0($sp)
    addi $sp, $sp, 12
    jr $ra

# --- NOVA FUNCAO AUXILIAR PARA Q3: Igual a anterior mas sem salvar ra para chaining simples ---
print_custom_bits_binary_only:
    move $t6, $a0    # valor
    move $t7, $a1    # bits
    addi $t7, $t7, -1

pcbbo_loop:
    srlv $t1, $t6, $t7
    andi $a0, $t1, 1
    li $v0, 1
    syscall
    
    addi $t7, $t7, -1
    bge $t7, $zero, pcbbo_loop
    jr $ra

print_hex_digit:
    la $t5, hex_digits      
    add $t5, $t5, $a0        
    lb $a0, 0($t5)            
    
    li $v0, 11              
    syscall
    jr $ra