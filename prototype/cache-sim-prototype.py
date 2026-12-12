# Protótipo em Python para o Projeto Final da U3
from math import floor

# cada linha do cache contém um bit de validade (0/1), tag e o bloco
# config 1
config_a = [{"bit_de_validade": 0, "tag": 0, "bloco": ["", ""]}, {"bit_de_validade": 0, "tag": 0, "bloco": ["", ""]}, {"bit_de_validade": 0, "tag": 0, "bloco": ["", ""]}, {"bit_de_validade": 0, "tag": 0, "bloco": ["", ""]}]
# config 2
config_b = [{"bit_de_validade": 0, "tag": 0, "bloco": ["", "", "", ""]}, {"bit_de_validade": 0, "tag": 0, "bloco": ["", "", "", ""]}, {"bit_de_validade": 0, "tag": 0, "bloco": ["", "", "", ""]}, {"bit_de_validade": 0, "tag": 0, "bloco": ["", "", "", ""]}]

# memoria principal
main_memory = [str(x) for x in range(10, 330, 10)]

# estatisticas
n_hits = 0
n_miss = 0

print("""\n=== SIMULADOR DE MEMORIA CACHE ===

Selecione a configuracao:

1 - Cache com 2 palavras por bloco
2 - Cache com 4 palavras por bloco
""")

opt = int(input(">> Opcao: "))

if (opt == 1):
    cache = config_a
    words_per_block = 2

elif (opt == 2):
    cache = config_b
    words_per_block = 4
    
else:
    raise ValueError("[ERR]: Selecione uma opcao valida!")


while(1):

    address = int(input(">> Insira um endereco: "))

    if (address > 31 or address < -1):
        raise ValueError("[ERR]: Endereco deve estar entre 0 e 31.")
    
    elif (address == -1): # printa estatísticas e estado atual da memória e cache
        print("\n=== MEMORIA PRINCIPAL FINAL ===\n")
        print("Endereco | Valor")
        for i, word in enumerate(main_memory):
            print(f"{i:02d} | {word}")

        print("\n=== CACHE FINAL ===")

        try:

            for index, line in enumerate(cache):
                print()
                print(f"Linha {index}")
                print(f"Valido: {line['bit_de_validade']}")
                
                if (line["bit_de_validade"] == 1):
                    print(f"Tag: {line['tag']}")
                    main_mem_block = line["tag"] * 4 + index
                    print(f"Bloco da memoria: {main_mem_block}")
                    c = main_mem_block * words_per_block

                    for word in line["bloco"]:
                        print(f"Palavra {c}: {word}")
                        c += 1
                else:
                    print("Tag: -")
                    print("Conteudo: vazio")

        except:
            raise ValueError("[ERR]: Erro ao ler o cache!")

        n_total = n_hits + n_miss
        print("\n=== ESTATISTICAS FINAIS ===\n")
        print(f"Configuracao: {words_per_block} por bloco\n")
        print(f"Total de acessos: {n_total}")
        print(f"Hits: {n_hits}")
        print(f"Misses: {n_miss}\n")

        if (n_total == 0):
            print("Taxa de hit: 0%")
            print("Taxa de miss: 0%")
        else:
            print(f"Taxa de hit: {floor((n_hits / n_total) * 100)}%")
            print(f"Taxa de miss: {floor((n_miss / n_total) * 100)}%")

        break


    main_mem_block = address // words_per_block # block in main memory
    line_index = main_mem_block % 4 # index of the cache line
    tag = main_mem_block // 4 # expected tag in the cache block
    offset = address % words_per_block

    print(f"\nBloco da memoria: {main_mem_block}")
    print(f"Linha do cache: {line_index}")
    print(f"Tag: {tag}")

    if (cache[line_index]["bit_de_validade"] == 1 and cache[line_index]["tag"] == tag):
        result = "HIT"
        value = cache[line_index]["bloco"][offset]
        n_hits += 1
    else:
        result = "MISS"
        value = main_memory[address]
        n_miss += 1
        cache[line_index]["bit_de_validade"] = 1
        cache[line_index]["tag"] = tag

    print(f"Resultado: {result}\n")

    print(f"Palavra solicitada: {address}")
    print(f"Origem do dado: {'CACHE' if result == 'HIT' else 'MEMORIA PRINCIPAL'}")
    print(f"Valor encontrado: {value}")

    if (result == "MISS"):
        print("Bloco carregado no cache: ")
        c = 0
        for i in range(main_mem_block*words_per_block, main_mem_block*words_per_block + words_per_block):
            print(f"Palavra {i}: {main_memory[i]}")
            cache[line_index]["bloco"][c] = main_memory[i]
            c += 1
    print()