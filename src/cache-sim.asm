.data
# === main memory definiton ===
main_memory: .word 10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200, 210, 220, 230, 240, 250, 260, 270, 280, 290, 300, 310, 320

# === cache definition ===
# cache has 4 lines
valid: .word 0, 0, 0, 0
tags: .word 0, 0, 0, 0
# each line may have up to 4 words, so we need 4*4 = 16 pointers max
# (word_index = line*4 + offset)
cache_blocks: .word 0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0

# === config and stat vars ===
words_per_block: .word 0
n_hits: .word 0
n_miss: .word 0

# === terminal messages (there are a lot of them) ===
msg_menu: .asciiz "\n=== SIMULADOR DE MEMORIA CACHE ===\n\nSelecione a configuracao:\n\n1 - Cache com 2 palavras por bloco\n2 - Cache com 4 palavras por bloco\n\n"
msg_opt_prompt:   .asciiz ">> Opcao: "
err_opt:          .asciiz "\n[ERR]: Selecione uma opcao valida!\n"
msg_addr_prompt:  .asciiz ">> Insira um endereco: "
err_addr:         .asciiz "\n[ERR]: Endereco deve estar entre 0 e 31.\n"

msg_final_mem:    .asciiz "\n=== MEMORIA PRINCIPAL FINAL ===\n\nEndereco | Valor\n"
sep_pipe:         .asciiz " | "
newline:          .asciiz "\n"

msg_final_cache:  .asciiz "\n=== CACHE FINAL ===\n"
lbl_linha:        .asciiz "\nLinha "
lbl_valido:       .asciiz "Valido: "
lbl_tag:          .asciiz "Tag: "
lbl_tag_dash:     .asciiz "Tag: -\n"
lbl_cont_vazio:   .asciiz "Conteudo: vazio\n"
lbl_bloco_mem:    .asciiz "Bloco da memoria: "
lbl_linha_cache:  .asciiz "Linha do cache: "
lbl_palavra:      .asciiz "Palavra "
lbl_dois_pontos:  .asciiz ": "

msg_stats_hdr:    .asciiz "\n=== ESTATISTICAS FINAIS ===\n\nConfiguracao: "
lbl_por_bloco:    .asciiz " por bloco\n\n"
lbl_total_ac:     .asciiz "Total de acessos: "
lbl_hits:         .asciiz "Hits: "
lbl_misses:       .asciiz "Misses: "
lbl_taxa_hit:     .asciiz "Taxa de hit: "
lbl_taxa_miss:    .asciiz "Taxa de miss: "
lbl_0pct:         .asciiz "0%\n"
lbl_pct:          .asciiz "%\n"

lbl_resultado:    .asciiz "Resultado: "
str_hit:          .asciiz "HIT\n\n"
str_miss:         .asciiz "MISS\n\n"
lbl_pal_sol:      .asciiz "Palavra solicitada: "
lbl_origem:       .asciiz "Origem do dado: "
str_orig_cache:   .asciiz "CACHE\n"
str_orig_mem:     .asciiz "MEMORIA PRINCIPAL\n"
lbl_val_encont:   .asciiz "Valor encontrado: "
lbl_bloco_carreg: .asciiz "Bloco carregado no cache: \n"

.text # hey assembler, instructions begin here!
.globl main # make main global


# === Main ===
main:
    # print start menu
    li $v0, 4 # prepare "print" method
    la $a0, msg_menu # load msg_menu text into the argument register $a0
    syscall # print loaded text

    li $v0, 4
    la $a0, msg_opt_prompt
    syscall # print input prompt

    li $v0, 5 # prepare "read input" method
    syscall # read input
    move $t0, $v0 # copia o inteiro lido $v0 para $t0, liberando $v0 para outras syscalls

    beq $t0, 1, set_opt_1 # option 1
    beq $t0, 2, set_opt_2 # option 2

    # invalid option
    li $v0, 4
    la $a0, err_opt
    syscall # print error message
    li $v0, 10
    syscall # terminate program execution

# if (opt == 1):
set_opt_1:
    li $t1, 2
    sw $t1, words_per_block
    j main_loop

# elif (opt == 2):
set_opt_2:
    li $t1, 4
    sw $t1, words_per_block
    j main_loop

# while(1):
main_loop:
    li $v0, 4
    la $a0, msg_addr_prompt
    syscall
    
    li $v0, 5
    syscall # prompt for address
    move $s0, $v0 # frees up $v0 register

    beq $s0, -1, imprimir_final # time to print end stats!

    blt $s0, -1, erro_endereco
    bgt $s0, 31, erro_endereco

    lw $s1, words_per_block # $s1 = words_per_block

    div $s0, $s1
    mflo $s2 # $s2 <==> main_mem_block = address // words_per_block

    li $t0, 4
    div $s2, $t0      # main_mem_block // 4
    mfhi $s3          # remainder <==> line_index = main_mem_block % 4
    mflo $s4          # quotient  <==> tag = main_mem_block // 4

    rem $s5, $s0, $s1 # remainder <==> offset = address % words_per_block

    # === print block, line, tag ===
    li $v0, 4
    la $a0, newline
    syscall
    li $v0, 4
    la $a0, lbl_bloco_mem
    syscall
    li $v0, 1
    move $a0, $s2
    syscall
    li $v0, 4
    la $a0, newline
    syscall
    li $v0, 4
    la $a0, lbl_linha_cache
    syscall
    li $v0, 1
    move $a0, $s3
    syscall
    li $v0, 4
    la $a0, newline
    syscall
    li $v0, 4
    la $a0, lbl_tag
    syscall
    li $v0, 1
    move $a0, $s4
    syscall
    li $v0, 4
    la $a0, newline
    syscall
    # ==============================

    # verify valid[line_index] == 1
    sll $t0, $s3, 2 # offset in bytes (line_index * 4)
    lw $t1, valid($t0)
    bne $t1, 1, trata_miss

    # verify tags[line_index] == tag
    lw $t2, tags($t0)
    bne $t2, $s4, trata_miss

    # if (cache[line_index]["bit_de_validade"] == 1 and cache[line_index]["tag"] == tag):
    # ===== HIT =====
    li $s6, 1           # $s6 <==> result = "HIT"
    lw $t3, n_hits      # increment n_hits counter
    addi $t3, $t3, 1
    sw $t3, n_hits

    sll $t4, $s3, 4             # line_index * 16 bytes (4 words)
    sll $t5, $s5, 2             # offset * 4 bytes
    add $t4, $t4, $t5           # line_index * 4 + offset
    lw $s7, cache_blocks($t4)   # $s7 <==> value = cache_blocks[line_index * 4 + offset]

    j imprime_resultado_acesso

# else:
trata_miss:
    li $s6, 0         # $s6 <==> result = "MISS"
    lw $t3, n_miss    # increment n_miss
    addi $t3, $t3, 1
    sw $t3, n_miss

    # value = main_memory[address]
    sll $t4, $s0, 2
    lw $s7, main_memory($t4)

    # update valid[line_index] = 1 e tags[line_index] = tag
    sll $t0, $s3, 2
    li $t1, 1
    sw $t1, valid($t0)
    sw $s4, tags($t0)

    # Load block into cache
    # base_mem_idx = main_mem_block * words_per_block
    mul $t6, $s2, $s1   # $t6 = indice inicial na memoria principal
    li $t7, 0           # contador de loop (c)
    sll $t8, $s3, 4     # $t8 = base em bytes da linha no cache_blocks

    j carrega_bloco_loop

# for i in range(main_mem_block*words_per_block, main_mem_block*words_per_block + words_per_block):
carrega_bloco_loop:
    bge $t7, $s1, imprime_resultado_acesso

    add $t9, $t6, $t7           # indice da palavra na memoria principal
    sll $t9, $t9, 2
    lw $t1, main_memory($t9)       # ponteiro da palavra na memoria

    sll $t2, $t7, 2
    add $t2, $t8, $t2
    sw $t1, cache_blocks($t2)   # salva no cache

    addi $t7, $t7, 1
    j carrega_bloco_loop


imprime_resultado_acesso:
    # print(f"Resultado: {result}\n")
    li $v0, 4
    la $a0, lbl_resultado
    syscall
    beq $s6, 1, print_hit_txt
    li $v0, 4
    la $a0, str_miss
    syscall
    j print_detalhes_acesso

print_hit_txt:
    li $v0, 4
    la $a0, str_hit
    syscall

print_detalhes_acesso:
    # print(f"Palavra solicitada: {address}")
    li $v0, 4
    la $a0, lbl_pal_sol
    syscall
    li $v0, 1
    move $a0, $s0
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    # print(f"Origem do dado: {'CACHE' if result == 'HIT' else 'MEMORIA PRINCIPAL'}")
    li $v0, 4
    la $a0, lbl_origem
    syscall
    beq $s6, 1, print_orig_cache
    li $v0, 4
    la $a0, str_orig_mem
    syscall
    j print_valor_encontrado

print_orig_cache:
    li $v0, 4
    la $a0, str_orig_cache
    syscall

print_valor_encontrado:
    # print(f"Valor encontrado: {value}")
    li $v0, 4
    la $a0, lbl_val_encont
    syscall
    li $v0, 1
    move $a0, $s7
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    # if (result == "MISS")
    bne $s6, $zero, fim_iteracao

    li $v0, 4
    la $a0, lbl_bloco_carreg
    syscall

    mul $t6, $s2, $s1           # inicio do bloco na memoria principal
    li $t7, 0                   # c = 0

# for i in range(main_mem_block*words_per_block, main_mem_block*words_per_block + words_per_block):
print_bloco_carreg_loop:
    bge $t7, $s1, fim_iteracao

    add $t9, $t6, $t7           # numero da palavra (i)
    li $v0, 4
    la $a0, lbl_palavra
    syscall
    li $v0, 1
    move $a0, $t9
    syscall
    li $v0, 4
    la $a0, lbl_dois_pontos
    syscall

    sll $t9, $t9, 2
    lw $a0, main_memory($t9)
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, newline
    syscall

    addi $t7, $t7, 1
    j print_bloco_carreg_loop


fim_iteracao:
    li $v0, 4
    la $a0, newline
    syscall
    j main_loop

# raise ValueError("[ERR]: Endereco deve estar entre 0 e 31.")
erro_endereco:
    li $v0, 4
    la $a0, err_addr
    syscall
    li $v0, 10
    syscall

# ====================================================
# final state of memory/cache and stats (address = -1)
# ====================================================
# print("\n=== MEMORIA PRINCIPAL FINAL ===\n")
# print("Endereco | Valor")
imprimir_final:
    li $v0, 4
    la $a0, msg_final_mem
    syscall

    li $t0, 0 # i = 0, 1, ..., 31
    
loop_mem_final:
    # if we're at the end of the loop, move on to print("\n=== CACHE FINAL ===")
    bge $t0, 32, print_cache_final
    
    # print(f"{i:02d} | {word}")
    li $v0, 1
    move $a0, $t0
    syscall

    # "|" separator
    li $v0, 4
    la $a0, sep_pipe
    syscall

    # word
    sll $t1, $t0, 2
    lw $a0, main_memory($t1)
    li $v0, 1
    syscall
    
    # \n
    li $v0, 4
    la $a0, newline
    syscall
    
    # increment loop counter
    addi $t0, $t0, 1
    j loop_mem_final

print_cache_final:
    # print("\n=== CACHE FINAL ===")
    li $v0, 4
    la $a0, msg_final_cache
    syscall

    lw $s1, words_per_block
    li $s3, 0 # index = 0, 1, 2, 3

loop_cache_final:
    # if we're at the end of the loop, move on to print("\n=== ESTATISTICAS FINAIS ===\n")
    bge $s3, 4, print_estatisticas
    
    # print the cache entries
    li $v0, 4
    la $a0, lbl_linha
    syscall
    li $v0, 1
    move $a0, $s3
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    sll $t0, $s3, 2
    lw $t1, valid($t0)

    li $v0, 4
    la $a0, lbl_valido
    syscall
    li $v0, 1
    move $a0, $t1
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    bne $t1, 1, linha_invalida_final

    # Linha valida: imprime Tag, Bloco da memoria e Palavras
    lw $s4, tags($t0)

    li $v0, 4
    la $a0, lbl_tag
    syscall
    li $v0, 1
    move $a0, $s4
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    # main_mem_block = tag * 4 + index
    sll $s2, $s4, 2
    add $s2, $s2, $s3

    li $v0, 4
    la $a0, lbl_bloco_mem
    syscall
    li $v0, 1
    move $a0, $s2
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    # c = main_mem_block * words_per_block
    mul $t2, $s2, $s1           # $t2 = numero da palavra (c)
    li $t3, 0                   # offset dentro da linha (0 .. words_per_block - 1)
    sll $t4, $s3, 4             # base em bytes da linha no cache_blocks

loop_palavras_linha:
    bge $t3, $s1, prox_linha_final

    li $v0, 4
    la $a0, lbl_palavra
    syscall
    li $v0, 1
    move $a0, $t2
    syscall
    li $v0, 4
    la $a0, lbl_dois_pontos
    syscall

    sll $t5, $t3, 2
    add $t5, $t4, $t5
    lw $a0, cache_blocks($t5)
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, newline
    syscall

    addi $t2, $t2, 1
    addi $t3, $t3, 1
    j loop_palavras_linha

linha_invalida_final:
    li $v0, 4
    la $a0, lbl_tag_dash
    syscall
    li $v0, 4
    la $a0, lbl_cont_vazio
    syscall

prox_linha_final:
    addi $s3, $s3, 1
    j loop_cache_final

# print("\n=== ESTATISTICAS FINAIS ===\n")
print_estatisticas:
    lw $t0, n_hits
    lw $t1, n_miss
    add $t2, $t0, $t1           # n_total
    lw $t3, words_per_block

    li $v0, 4
    la $a0, msg_stats_hdr
    syscall
    li $v0, 1
    move $a0, $t3
    syscall
    li $v0, 4
    la $a0, lbl_por_bloco
    syscall

    li $v0, 4
    la $a0, lbl_total_ac
    syscall
    li $v0, 1
    move $a0, $t2
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    li $v0, 4
    la $a0, lbl_hits
    syscall
    li $v0, 1
    move $a0, $t0
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    li $v0, 4
    la $a0, lbl_misses
    syscall
    li $v0, 1
    move $a0, $t1
    syscall
    li $v0, 4
    la $a0, newline
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    li $v0, 4
    la $a0, lbl_taxa_hit
    syscall
    beq $t2, $zero, taxa_zero_hit

    mul $t4, $t0, 100
    div $t4, $t2
    mflo $a0
    li $v0, 1
    syscall
    li $v0, 4
    la $a0, lbl_pct
    syscall
    j print_taxa_miss

taxa_zero_hit:
    li $v0, 4
    la $a0, lbl_0pct
    syscall

print_taxa_miss:
    li $v0, 4
    la $a0, lbl_taxa_miss
    syscall
    beq $t2, $zero, taxa_zero_miss

    mul $t4, $t1, 100
    div $t4, $t2
    mflo $a0
    li $v0, 1
    syscall
    li $v0, 4
    la $a0, lbl_pct
    syscall
    j sair_programa

taxa_zero_miss:
    li $v0, 4
    la $a0, lbl_0pct
    syscall

sair_programa:
    li $v0, 10
    syscall