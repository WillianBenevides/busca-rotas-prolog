# Busca de Rotas entre Cidades em Prolog — BFS × A\*

Trabalho Prático de Prolog — Inteligência Artificial

**Grupo:** Willian Benevides e Gabriel Miyamoto
**Tema:** Busca de rotas entre cidades do estado do Rio de Janeiro
**Algoritmos:** Busca em Largura (BFS) e A\* com heurística de distância em linha reta

---

## Sumário

1. [Descrição do problema](#1-descrição-do-problema)
2. [Representação em Prolog](#2-representação-em-prolog)
3. [Algoritmos de busca](#3-algoritmos-de-busca)
4. [Como executar](#4-como-executar)
5. [Demonstração: consultas e resultados](#5-demonstração-consultas-e-resultados)
6. [Análise comparativa: BFS × A\*](#6-análise-comparativa-bfs--a)
7. [Testes automatizados](#7-testes-automatizados)
8. [Estrutura do repositório](#8-estrutura-do-repositório)

---

## 1. Descrição do problema

Dado um mapa rodoviário com **36 cidades do estado do Rio de Janeiro** ligadas por **50 estradas**, o objetivo é encontrar uma rota entre uma cidade de **origem** e uma de **destino**.

O mapa cobre todas as regiões do estado: Metropolitana, Serrana, Baixadas Litorâneas (Região dos Lagos), Norte e Noroeste Fluminense, Centro-Sul, Médio Paraíba e Costa Verde.

O problema é modelado como uma **busca em espaço de estados**:

| Elemento | No problema |
|---|---|
| **Estado** | A cidade onde o viajante está |
| **Estado inicial** | A cidade de origem |
| **Ações** | Seguir por uma estrada para uma cidade vizinha |
| **Teste de objetivo** | A cidade atual é o destino |
| **Custo do caminho** | Soma das distâncias rodoviárias (km) |

A pergunta central do trabalho é: **"menor número de trechos" é a mesma coisa que "menor distância"?** A busca em largura responde à primeira pergunta; o A\* responde à segunda. Comparamos os dois para mostrar quando e por quanto eles diferem, e quanto trabalho cada um faz.

### Mapa

As distâncias são aproximações de rotas rodoviárias reais, arredondadas para fins didáticos. As coordenadas (latitude/longitude) são usadas apenas pela heurística.

```mermaid
graph LR
  rio_de_janeiro ---|17| niteroi
  rio_de_janeiro ---|24| duque_de_caxias
  rio_de_janeiro ---|40| nova_iguacu
  rio_de_janeiro ---|72| itaguai
  niteroi ---|12| sao_goncalo
  niteroi ---|42| marica
  sao_goncalo ---|27| itaborai
  duque_de_caxias ---|20| nova_iguacu
  duque_de_caxias ---|36| mage
  nova_iguacu ---|42| itaguai
  mage ---|35| itaborai
  marica ---|32| itaborai
  duque_de_caxias ---|45| petropolis
  mage ---|58| teresopolis
  itaborai ---|48| cachoeiras_de_macacu
  petropolis ---|50| teresopolis
  petropolis ---|66| tres_rios
  teresopolis ---|75| nova_friburgo
  cachoeiras_de_macacu ---|50| nova_friburgo
  nova_friburgo ---|60| cantagalo
  tres_rios ---|115| cantagalo
  itaborai ---|32| rio_bonito
  marica ---|45| saquarema
  rio_bonito ---|45| araruama
  rio_bonito ---|60| casimiro_de_abreu
  saquarema ---|26| araruama
  araruama ---|42| cabo_frio
  cabo_frio ---|26| buzios
  cabo_frio ---|48| rio_das_ostras
  buzios ---|34| rio_das_ostras
  casimiro_de_abreu ---|32| rio_das_ostras
  casimiro_de_abreu ---|52| macae
  rio_das_ostras ---|30| macae
  macae ---|105| campos_dos_goytacazes
  campos_dos_goytacazes ---|55| sao_fidelis
  campos_dos_goytacazes ---|102| itaperuna
  sao_fidelis ---|60| santo_antonio_de_padua
  santo_antonio_de_padua ---|58| itaperuna
  cantagalo ---|80| santo_antonio_de_padua
  tres_rios ---|72| valenca
  valenca ---|38| vassouras
  vassouras ---|50| pirai
  pirai ---|70| nova_iguacu
  pirai ---|32| volta_redonda
  volta_redonda ---|12| barra_mansa
  barra_mansa ---|38| resende
  itaguai ---|40| mangaratiba
  mangaratiba ---|60| angra_dos_reis
  angra_dos_reis ---|100| paraty
  barra_mansa ---|90| angra_dos_reis
```

---

## 2. Representação em Prolog

O mapa é um **grafo não direcionado e ponderado**, escrito como fatos em [`src/mapa.pl`](src/mapa.pl).

**Vértices** — cada cidade com sua posição geográfica:

```prolog
cidade(rio_de_janeiro, -22.9068, -43.1729).
cidade(niteroi,        -22.8833, -43.1036).
```

**Arestas** — cada estrada com sua distância em km, declarada **uma única vez**:

```prolog
estrada(rio_de_janeiro, niteroi,     17).
estrada(niteroi,        sao_goncalo, 12).
```

**Simetria** — uma regra transforma as estradas em ligações de mão dupla, sem duplicar fatos:

```prolog
vizinho(A, B, Km) :- estrada(A, B, Km).
vizinho(A, B, Km) :- estrada(B, A, Km).
```

**Heurística** — a distância em linha reta entre duas cidades, calculada a partir das coordenadas pela fórmula de Haversine (distância sobre a superfície da Terra):

```prolog
distancia_reta(A, B, Km) :-
    cidade(A, Lat1, Lon1), cidade(B, Lat2, Lon2),
    R = 6371.0,
    DLat is (Lat2 - Lat1) * pi / 180,
    DLon is (Lon2 - Lon1) * pi / 180,
    Fi1 is Lat1 * pi / 180, Fi2 is Lat2 * pi / 180,
    H is sin(DLat/2)**2 + cos(Fi1) * cos(Fi2) * sin(DLon/2)**2,
    Km is 2 * R * asin(sqrt(H)).
```

**Caminhos** são listas de cidades. Durante a busca elas ficam **invertidas** (`[Atual, ..., Origem]`), porque colocar um elemento na cabeça de uma lista é O(1) em Prolog. No fim o caminho é revertido com `reverse/2`.

---

## 3. Algoritmos de busca

Todo o código está em [`src/busca.pl`](src/busca.pl).

### 3.1 Busca em Largura (BFS) — não informada

A fronteira é uma **fila (FIFO)**: o caminho mais antigo sai primeiro, e os caminhos novos entram **no fim** da lista. Assim a busca examina todos os caminhos de 1 trecho, depois todos os de 2 trechos, e assim por diante.

```prolog
bfs(Origem, Destino, Caminho, Expandidos) :-
    bfs_laco([[Origem]], [Origem], Destino, 0, CaminhoInv, Expandidos),
    reverse(CaminhoInv, Caminho).

% Caso base: o caminho na frente da fila chegou ao destino
bfs_laco([[Destino | Resto] | _], _, Destino, N, [Destino | Resto], N) :- !.
% Passo: retira o primeiro caminho, gera os filhos, coloca-os no FIM da fila
bfs_laco([[Atual | Resto] | Fila], Visitados, Destino, N0, Caminho, N) :-
    N1 is N0 + 1,
    vizinhos_ordenados(Atual, Vizinhos),
    findall(V, ( member(V-_, Vizinhos), \+ memberchk(V, Visitados) ), Novos),
    findall([V, Atual | Resto], member(V, Novos), NovosCaminhos),
    append(Visitados, Novos, Visitados1),
    append(Fila, NovosCaminhos, Fila1),          % FIFO
    bfs_laco(Fila1, Visitados1, Destino, N1, Caminho, N).
```

- As cidades entram na lista de **visitados** quando são colocadas na fila, para que nenhuma cidade seja enfileirada duas vezes.
- **Garante:** o caminho com o **menor número de trechos**. É completa e ótima **apenas se todos os trechos tiverem o mesmo custo**.
- **Não garante:** a menor distância em km, porque **ignora o peso das arestas**.
- Quando há vários caminhos com o mesmo número de trechos, a BFS fica com o primeiro que encontra (os vizinhos são gerados em ordem alfabética), sem olhar os km.

### 3.2 A\* — informada (heurística)

A fronteira é uma **fila de prioridade**: uma lista mantida **ordenada por** `f(n) = g(n) + h(n)`, em que

- `g(n)` = km já percorridos da origem até `n` (custo real);
- `h(n)` = distância em linha reta de `n` até o destino (estimativa).

Cada nó da fronteira é o termo `no(F, G, CaminhoInvertido)`.

O laço principal (as chamadas `passo/2`, que só imprimem quando o modo passo a passo está ligado, foram omitidas):

```prolog
a_estrela(Origem, Destino, Caminho, Km, Expandidos) :-
    distancia_reta(Origem, Destino, H0),
    astar_laco([no(H0, 0, [Origem])], [], Destino, 0, CaminhoInv, Km, Expandidos),
    reverse(CaminhoInv, Caminho).

% 1. O nó de menor f é o destino -> solução encontrada
astar_laco([no(_, G, [Destino | R]) | _], _, Destino, N, [Destino | R], G, N) :- !.
% 2. O nó já foi expandido por um caminho melhor -> descarta
astar_laco([no(_, _, [Atual | _]) | Abertos], Fechados, Destino, N0, C, Km, N) :-
    memberchk(Atual, Fechados), !,
    astar_laco(Abertos, Fechados, Destino, N0, C, Km, N).
% 3. Expande: gera os filhos, calcula f = g + h e insere em ordem na fronteira
astar_laco([no(_, G, [Atual | R]) | Abertos], Fechados, Destino, N0, C, Km, N) :-
    N1 is N0 + 1,
    Fechados1 = [Atual | Fechados],
    vizinhos_ordenados(Atual, Vizinhos),
    findall(no(F, G1, [V, Atual | R]),
            ( member(V-D, Vizinhos), \+ memberchk(V, Fechados1),
              G1 is G + D,
              distancia_reta(V, Destino, H),
              F is G1 + H ),
            Filhos),
    foldl(inserir_ordenado, Filhos, Abertos, Abertos1),
    astar_laco(Abertos1, Fechados1, Destino, N1, C, Km, N).
```

Dois detalhes garantem a **otimalidade** do A\*:

1. **O teste de objetivo é feito ao retirar o nó da fronteira**, e não ao gerá-lo. Um caminho mais curto até o destino ainda pode estar na fronteira quando o destino é gerado pela primeira vez.
2. **A heurística é admissível e consistente.** Nenhuma estrada é mais curta que a linha reta entre suas pontas. Logo `h(n)` nunca superestima o custo real (**admissível**) e, pela desigualdade triangular, `h(n) ≤ custo(n, m) + h(m)` para toda estrada `(n, m)` (**consistente**). Com uma heurística consistente, o primeiro caminho expandido até uma cidade já é o melhor, e por isso dá para usar a lista de *fechados*.

O programa **confere** essa propriedade no próprio mapa (`verificar_heuristica.`). Na primeira versão do mapa, essa verificação encontrou três estradas com distância menor que a linha reta, que foram corrigidas.

### 3.3 Exemplo passo a passo do A\*: `rio_de_janeiro → nova_friburgo`

Saída do comando `passo_a_passo(rio_de_janeiro, nova_friburgo).`, com `h = f − g`:

| Passo | Nó expandido | g | h | f = g + h |
|---|---|---|---|---|
| 1 | rio_de_janeiro | 0 | 95,8 | **95,8** |
| 2 | niteroi | 17 | 89,0 | **106,0** |
| 3 | sao_goncalo | 29 | 81,0 | **110,0** |
| 4 | itaborai | 56 | 61,5 | **117,5** |
| 5 | duque_de_caxias | 24 | 97,8 | **121,8** |
| 6 | mage | 60 | 66,8 | **126,8** |
| 7 | cachoeiras_de_macacu | 104 | 23,7 | **127,7** |
| 8 | marica | 59 | 76,8 | **135,8** |
| 9 | rio_bonito | 88 | 48,1 | **136,1** |
| 10 | petropolis | 69 | 71,0 | **140,0** |
| 11 | nova_iguacu | 40 | 108,4 | **148,4** |
| — | nova_iguacu (f = 152,4) | | | *já fechada → descartada* |
| ✔ | nova_friburgo | 154 | 0 | **154,0** — objetivo retirado da fronteira |

O A\* expande **11 nós** e encontra a rota de **154 km**, pela RJ-116 (`Niterói → São Gonçalo → Itaboraí → Cachoeiras de Macacu`). A BFS devolve uma rota de **193 km**, via Magé e Teresópolis, porque essa rota tem **um trecho a menos** (4 contra 5).

Repare que o A\* chega a expandir Duque de Caxias, Petrópolis e Nova Iguaçu: enquanto o `f` delas for menor que 154, elas ainda podem levar a uma rota melhor, e o algoritmo só pode parar quando tiver certeza.

---

## 4. Como executar

### Requisitos

- [SWI-Prolog](https://www.swi-prolog.org/) 9 ou mais recente (testado na versão 11.0.1).
  - macOS: `brew install swi-prolog`
  - Ubuntu/Debian: `sudo apt install swi-prolog`
  - Windows: instalador em swi-prolog.org

### Modo interativo

Na pasta do projeto:

```bash
swipl src/rotas.pl
```

```prolog
?- ajuda.
?- comparar(rio_de_janeiro, nova_friburgo).
```

### Executar online, sem instalar nada (SWISH)

O [SWISH](https://swish.swi-prolog.org) é o ambiente web oficial do SWI-Prolog. Como ele trabalha com **um arquivo só**, o projeto tem uma versão unificada em [`swish/rotas_swish.pl`](swish/rotas_swish.pl), que junta `mapa.pl`, `busca.pl` e `rotas.pl`.

1. Acesse https://swish.swi-prolog.org e clique em **Program**.
2. Apague o conteúdo de exemplo e cole todo o conteúdo de `swish/rotas_swish.pl`.
3. No campo de consulta (canto inferior direito), digite por exemplo `comparar(rio_de_janeiro, nova_friburgo).` e clique em **Run!**.

O conteúdo é o mesmo de `src/`, sem as diretivas de módulo. Se algo mudar em `src/`, esse arquivo precisa ser atualizado junto.

### Executar a demonstração completa (sem modo interativo)

```bash
swipl -q -g demo -t halt src/rotas.pl
```

### Comandos disponíveis

| Comando | O que faz |
|---|---|
| `cidades.` | Lista as cidades e o total de estradas |
| `vizinhos(C).` | Mostra as estradas que saem de `C`, com km e linha reta |
| `rota_bfs(O, D).` | Rota pela BFS (menos trechos) |
| `rota_astar(O, D).` | Rota pelo A\* (menor distância) |
| `passo_a_passo(O, D).` | Mostra cada nó que o A\* expande, com `g` e `f` |
| `comparar(O, D).` | Tabela com BFS e A\* lado a lado |
| `verificar_heuristica.` | Confere se a heurística é consistente no mapa |
| `experimento.` | Roda BFS × A\* em todos os 1260 pares de cidades |
| `demo.` | Executa todos os exemplos abaixo |

Predicados "puros", que podem ser usados em consultas próprias:

```prolog
bfs(Origem, Destino, Caminho, Expandidos)
a_estrela(Origem, Destino, Caminho, Km, Expandidos)
distancia_reta(A, B, Km)
custo_caminho(Caminho, Km)
```

---

## 5. Demonstração: consultas e resultados

> **Expandidos** = nós retirados da fronteira e expandidos (métrica de esforço da busca).
> **Inferências** = passos de resolução que o Prolog executou (medidos com `statistics/2`).

### 5.1 Consultas diretas

```prolog
?- bfs(rio_de_janeiro, nova_friburgo, Caminho, Exp), custo_caminho(Caminho, Km).
Caminho = [rio_de_janeiro, duque_de_caxias, mage, teresopolis, nova_friburgo],
Exp = 20,
Km = 193.

?- a_estrela(rio_de_janeiro, nova_friburgo, Caminho, Km, Exp).
Caminho = [rio_de_janeiro, niteroi, sao_goncalo, itaborai,
           cachoeiras_de_macacu, nova_friburgo],
Km = 154,
Exp = 11.

?- distancia_reta(rio_de_janeiro, cabo_frio, D).
D = 117.22927113659205.

?- a_estrela(rio_de_janeiro, X, _, Km, _), Km > 280.   % cidades a mais de 280 km da capital
X = campos_dos_goytacazes, Km = 305 ;
X = sao_fidelis, Km = 354 ;
X = santo_antonio_de_padua, Km = 294 ;
X = itaperuna, Km = 352 ;
false.
```

### 5.2 Verificação da heurística

```
?- verificar_heuristica.
Verificando 50 estradas...
OK: toda estrada >= linha reta. Heuristica consistente e admissivel.
```

### 5.3 O exemplo principal: `rio_de_janeiro → nova_friburgo`

```
=== Comparacao: rio_de_janeiro -> nova_friburgo  (linha reta: 95.8 km) ===

Algoritmo         Trechos  Km       Expandidos  Inferencias
--------------------------------------------------------------
BFS               4        193      20          1496
A*                5        154      11          1186
--------------------------------------------------------------

Caminhos encontrados:
  BFS             rio_de_janeiro -> duque_de_caxias -> mage -> teresopolis -> nova_friburgo
  A*              rio_de_janeiro -> niteroi -> sao_goncalo -> itaborai -> cachoeiras_de_macacu -> nova_friburgo
```

- a **BFS** sobe a serra por Teresópolis: 4 trechos, mas **193 km**;
- o **A\*** acha a rota ótima pela RJ-116: 5 trechos e **154 km**, expandindo **11 nós** contra 20 da BFS.

### 5.4 Quando os dois concordam: `rio_de_janeiro → cabo_frio`

```
Algoritmo         Trechos  Km       Expandidos  Inferencias
--------------------------------------------------------------
BFS               5        172      29          2227
A*                5        172      10          933
--------------------------------------------------------------
```

Os dois acham a mesma rota (`rio_de_janeiro → niteroi → marica → saquarema → araruama → cabo_frio`), mas o A\* expande **10 nós contra 29** da BFS. A heurística evita explorar cidades na direção errada, como a Baixada, o Sul Fluminense e a Costa Verde.

### 5.5 A maior diferença: `macae → petropolis`

```
Algoritmo         Trechos  Km       Expandidos  Inferencias
--------------------------------------------------------------
BFS               6        526      23          1642
A*                6        260      16          1459
--------------------------------------------------------------

Caminhos encontrados:
  BFS             macae -> campos_dos_goytacazes -> itaperuna -> santo_antonio_de_padua -> cantagalo -> tres_rios -> petropolis
  A*              macae -> casimiro_de_abreu -> rio_bonito -> itaborai -> mage -> duque_de_caxias -> petropolis
```

As duas rotas têm **6 trechos**. Para a BFS elas são equivalentes, e ela fica com a primeira que encontra: uma volta pelo Norte e Noroeste Fluminense de **526 km**, o **dobro** da rota ótima (260 km).

### 5.6 Uma rota longa: `paraty → campos_dos_goytacazes`

```
Algoritmo         Trechos  Km       Expandidos  Inferencias
--------------------------------------------------------------
BFS               11       749      35          2618
A*                11       577      29          2551
--------------------------------------------------------------
```

Atravessando o estado inteiro, a BFS anda **172 km a mais** que o A\*. Em rotas longas o A\* expande quase tantos nós quanto a BFS (29 contra 35), porque a linha reta fica bem menor que a distância real quando a rota precisa contornar a Baía de Guanabara e a serra.

---

## 6. Análise comparativa: BFS × A\*

O comando `experimento.` roda os dois algoritmos em **todos os 1260 pares ordenados** de cidades distintas:

```
=== Experimento: BFS x A* em todos os 1260 pares de cidades ===

  Pares em que a BFS achou rota MAIS LONGA que o A*: 323 (25.6%)
  Distancia total somada  - BFS: 281993 km | A*: 264100 km (+6.8% na BFS)
  Maior diferenca em um unico par: 266 km
  Media de nos expandidos - BFS: 18.0 | A*: 9.8
  Pares em que o A* foi pior que a BFS em km: 0 (esperado: 0, pois o A* e otimo)
```

### Resumo

| Critério | BFS | A\* (linha reta) |
|---|---|---|
| Tipo | Não informada | Informada (heurística) |
| Estrutura da fronteira | Fila FIFO | Fila de prioridade por `f = g + h` |
| Usa o peso das arestas? | Não | Sim (`g`) |
| Usa conhecimento do domínio? | Não | Sim (coordenadas → `h`) |
| Otimiza | Nº de trechos | Distância em km |
| Completa? | Sim (grafo finito) | Sim (grafo finito) |
| Ótima em km? | **Não** — errou em 26% dos pares | **Sim** — 0 erros (heurística admissível) |
| Nós expandidos (média) | 18,0 | **9,8** (≈ 1,8× menos) |
| Complexidade (pior caso) | O(b^d) | O(b^d), mas na prática muito menor com uma boa `h` |

### Conclusões

1. **"Menos trechos" ≠ "menor distância".** Em um quarto dos pares a BFS escolhe uma rota mais longa, às vezes com o dobro da distância. A BFS só seria ótima se todas as estradas tivessem o mesmo comprimento.
2. **O A\* é ótimo e eficiente.** Ele sempre achou a menor distância (conferido por busca exaustiva nos testes) e expandiu, em média, quase metade dos nós da BFS.
3. **A heurística é o que faz a diferença.** O `g` garante a rota de menor distância; o `h` direciona a busca para o destino e evita expandir cidades na direção errada.
4. **A qualidade da heurística depende do terreno.** No Rio de Janeiro, a Baía de Guanabara e a Serra do Mar obrigam as estradas a dar voltas, então a linha reta subestima bastante a distância real. A heurística continua correta (admissível), mas guia menos a busca em rotas longas.
5. **A qualidade da heurística pode ser verificada.** A consistência da linha reta depende de uma propriedade dos dados (estrada ≥ linha reta), e o programa confere isso automaticamente.

---

## 7. Testes automatizados

O arquivo [`testes/testes.pl`](testes/testes.pl) usa o framework `plunit` e tem 19 testes, incluindo:

- simetria das estradas e integridade do mapa;
- propriedades da heurística (simetria, valor plausível e **consistência em todas as arestas × todos os destinos**);
- **BFS minimiza trechos em todos os pares** (procurando, por busca exaustiva, algum caminho com menos trechos);
- **A\* é ótimo em todos os pares** (procurando, por busca exaustiva, algum caminho mais curto);
- o A\* expande menos nós que a BFS, em média;
- a rota da BFS nunca é mais curta que a do A\*;
- a BFS não é ótima em km (Macaé → Petrópolis: 526 km × 260 km);
- o modo passo a passo não altera o resultado da busca.

```bash
swipl -g run_tests -t halt testes/testes.pl
```

```
% All 19 tests passed in 0.419 seconds (0.412 cpu)
```

---

## 8. Estrutura do repositório

```
.
├── README.md               este documento
├── src/
│   ├── mapa.pl             base de conhecimento: cidades e estradas (fatos)
│   ├── busca.pl            algoritmos: BFS e A*
│   └── rotas.pl            programa principal: comandos, comparação, demo
├── testes/
│   └── testes.pl           testes automatizados (plunit)
└── swish/
    └── rotas_swish.pl      versão em arquivo único para o SWISH
```

### Como estender

- **Adicionar uma cidade:** inclua `cidade(nome, Lat, Lon).` e ao menos uma `estrada/3` em `src/mapa.pl`, depois rode `verificar_heuristica.` para conferir se as distâncias são coerentes.
- **Trocar o mapa inteiro** (por exemplo, o clássico mapa da Romênia do livro de Russell & Norvig): basta substituir os fatos de `mapa.pl`. Os algoritmos não dependem do mapa. O projeto começou com um mapa do estado de São Paulo e foi trocado para o Rio de Janeiro sem mudar a lógica dos algoritmos.

---

## Referências

- RUSSELL, S.; NORVIG, P. *Inteligência Artificial: Uma Abordagem Moderna*. Capítulo 3: Resolução de problemas por meio de busca.
- BRATKO, I. *Prolog Programming for Artificial Intelligence*. Capítulos 11–12: busca em grafos e busca heurística.
- Documentação do SWI-Prolog: https://www.swi-prolog.org/pldoc/
