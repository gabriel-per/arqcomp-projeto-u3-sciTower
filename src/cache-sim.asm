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
    move $t0, $v0 # 