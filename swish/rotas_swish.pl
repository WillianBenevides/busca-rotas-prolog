/*  Versao em arquivo unico (mapa.pl + busca.pl + rotas.pl) para o SWISH.

    Exemplos de consulta:
      ajuda.
      comparar(rio_de_janeiro, nova_friburgo).
      passo_a_passo(rio_de_janeiro, nova_friburgo).
*/

% Mapa do estado do Rio de Janeiro (grafo nao direcionado e ponderado).
% cidade(Nome, Latitude, Longitude) e estrada(CidadeA, CidadeB, Km).
% Cada estrada aparece uma vez; a volta e dada por vizinho/3 (busca.pl).


% Regiao Metropolitana
cidade(rio_de_janeiro,         -22.9068, -43.1729).
cidade(niteroi,                -22.8833, -43.1036).
cidade(sao_goncalo,            -22.8268, -43.0539).
cidade(duque_de_caxias,        -22.7858, -43.3117).
cidade(nova_iguacu,            -22.7592, -43.4511).
cidade(itaguai,                -22.8522, -43.7753).
cidade(mage,                   -22.6556, -43.0403).
cidade(itaborai,               -22.7444, -42.8597).
cidade(marica,                 -22.9194, -42.8186).

% Regiao Serrana
cidade(petropolis,             -22.5050, -43.1786).
cidade(teresopolis,            -22.4125, -42.9664).
cidade(nova_friburgo,          -22.2819, -42.5311).
cidade(cachoeiras_de_macacu,   -22.4628, -42.6528).
cidade(cantagalo,              -21.9819, -42.3678).
cidade(tres_rios,              -22.1165, -43.2092).

% Baixadas Litoraneas (Regiao dos Lagos)
cidade(rio_bonito,             -22.7081, -42.6097).
cidade(saquarema,              -22.9203, -42.5103).
cidade(araruama,               -22.8728, -42.3431).
cidade(cabo_frio,              -22.8894, -42.0286).
cidade(buzios,                 -22.7469, -41.8817).
cidade(rio_das_ostras,         -22.5269, -41.9450).
cidade(casimiro_de_abreu,      -22.4806, -42.2042).

% Norte e Noroeste Fluminense
cidade(macae,                  -22.3708, -41.7869).
cidade(campos_dos_goytacazes,  -21.7622, -41.3181).
cidade(sao_fidelis,            -21.6458, -41.7469).
cidade(santo_antonio_de_padua, -21.5394, -42.1803).
cidade(itaperuna,              -21.2050, -41.8878).

% Centro-Sul e Medio Paraiba (Sul Fluminense)
cidade(vassouras,              -22.4039, -43.6628).
cidade(valenca,                -22.2456, -43.7006).
cidade(pirai,                  -22.6292, -43.8981).
cidade(volta_redonda,          -22.5231, -44.1042).
cidade(barra_mansa,            -22.5442, -44.1714).
cidade(resende,                -22.4689, -44.4469).

% Costa Verde
cidade(mangaratiba,            -22.9597, -44.0406).
cidade(angra_dos_reis,         -23.0067, -44.3181).
cidade(paraty,                 -23.2178, -44.7131).

% Regiao Metropolitana
estrada(rio_de_janeiro,        niteroi,                 17).
estrada(rio_de_janeiro,        duque_de_caxias,         24).
estrada(rio_de_janeiro,        nova_iguacu,             40).
estrada(rio_de_janeiro,        itaguai,                 72).
estrada(niteroi,               sao_goncalo,             12).
estrada(niteroi,               marica,                  42).
estrada(sao_goncalo,           itaborai,                27).
estrada(duque_de_caxias,       nova_iguacu,             20).
estrada(duque_de_caxias,       mage,                    36).
estrada(nova_iguacu,           itaguai,                 42).
estrada(mage,                  itaborai,                35).
estrada(marica,                itaborai,                32).

% Subida da serra e Regiao Serrana
estrada(duque_de_caxias,       petropolis,              45).
estrada(mage,                  teresopolis,             58).
estrada(itaborai,              cachoeiras_de_macacu,    48).
estrada(petropolis,            teresopolis,             50).
estrada(petropolis,            tres_rios,               66).
estrada(teresopolis,           nova_friburgo,           75).
estrada(cachoeiras_de_macacu,  nova_friburgo,           50).
estrada(nova_friburgo,         cantagalo,               60).
estrada(tres_rios,             cantagalo,              115).

% Baixadas Litoraneas (Regiao dos Lagos)
estrada(itaborai,              rio_bonito,              32).
estrada(marica,                saquarema,               45).
estrada(rio_bonito,            araruama,                45).
estrada(rio_bonito,            casimiro_de_abreu,       60).
estrada(saquarema,             araruama,                26).
estrada(araruama,              cabo_frio,               42).
estrada(cabo_frio,             buzios,                  26).
estrada(cabo_frio,             rio_das_ostras,          48).
estrada(buzios,                rio_das_ostras,          34).
estrada(casimiro_de_abreu,     rio_das_ostras,          32).
estrada(casimiro_de_abreu,     macae,                   52).
estrada(rio_das_ostras,        macae,                   30).

% Norte e Noroeste Fluminense
estrada(macae,                 campos_dos_goytacazes,  105).
estrada(campos_dos_goytacazes, sao_fidelis,             55).
estrada(campos_dos_goytacazes, itaperuna,              102).
estrada(sao_fidelis,           santo_antonio_de_padua,  60).
estrada(santo_antonio_de_padua, itaperuna,              58).
estrada(cantagalo,             santo_antonio_de_padua,  80).

% Centro-Sul e Medio Paraiba
estrada(tres_rios,             valenca,                 72).
estrada(valenca,               vassouras,               38).
estrada(vassouras,             pirai,                   50).
estrada(pirai,                 nova_iguacu,             70).
estrada(pirai,                 volta_redonda,           32).
estrada(volta_redonda,         barra_mansa,             12).
estrada(barra_mansa,           resende,                 38).

% Costa Verde
estrada(itaguai,               mangaratiba,             40).
estrada(mangaratiba,           angra_dos_reis,          60).
estrada(angra_dos_reis,        paraty,                 100).
estrada(barra_mansa,           angra_dos_reis,          90).

% Algoritmos de busca: BFS e A*.
% Caminhos ficam invertidos durante a busca e sao revertidos no final.


:- use_module(library(lists)).
:- use_module(library(apply)).

% Estradas de mao dupla.
vizinho(A, B, Km) :- estrada(A, B, Km).
vizinho(A, B, Km) :- estrada(B, A, Km).

% Ordem alfabetica, para os resultados nao dependerem da ordem dos fatos.
vizinhos_ordenados(Cidade, Lista) :-
    findall(V-Km, vizinho(Cidade, V, Km), L0),
    sort(L0, Lista).

custo_caminho([_], 0).
custo_caminho([A, B | Resto], Km) :-
    once(vizinho(A, B, D)),
    custo_caminho([B | Resto], Km0),
    Km is Km0 + D.

% Heuristica: distancia em linha reta (Haversine).
distancia_reta(A, B, Km) :-
    cidade(A, Lat1, Lon1),
    cidade(B, Lat2, Lon2),
    R = 6371.0,
    DLat is (Lat2 - Lat1) * pi / 180,
    DLon is (Lon2 - Lon1) * pi / 180,
    Fi1 is Lat1 * pi / 180,
    Fi2 is Lat2 * pi / 180,
    H is sin(DLat/2)**2 + cos(Fi1) * cos(Fi2) * sin(DLon/2)**2,
    Km is 2 * R * asin(sqrt(H)).

% BFS: a fronteira e uma fila (FIFO). Cidades sao marcadas como visitadas
% ao entrar na fila.
bfs(Origem, Destino, Caminho, Expandidos) :-
    bfs_laco([[Origem]], [Origem], Destino, 0, CaminhoInv, Expandidos),
    reverse(CaminhoInv, Caminho).

bfs_laco([[Destino | Resto] | _], _, Destino, N, [Destino | Resto], N) :- !.
bfs_laco([[Atual | Resto] | Fila], Visitados, Destino, N0, Caminho, N) :-
    N1 is N0 + 1,
    vizinhos_ordenados(Atual, Vizinhos),
    findall(V,
            ( member(V-_, Vizinhos), \+ memberchk(V, Visitados) ),
            Novos),
    findall([V, Atual | Resto], member(V, Novos), NovosCaminhos),
    append(Visitados, Novos, Visitados1),
    append(Fila, NovosCaminhos, Fila1),
    bfs_laco(Fila1, Visitados1, Destino, N1, Caminho, N).

% Executa Objetivo imprimindo cada passo da busca (usado por passo_a_passo/2).
:- dynamic mostrar_passos/0.
:- meta_predicate com_passos(0).
com_passos(Objetivo) :-
    setup_call_cleanup(assertz(mostrar_passos),
                       Objetivo,
                       retractall(mostrar_passos)).

passo(Formato, Args) :-
    (   mostrar_passos
    ->  format(Formato, Args)
    ;   true
    ).

% A*: fronteira ordenada por f = g + h, com nos no(F, G, CaminhoInvertido).
a_estrela(Origem, Destino, Caminho, Km, Expandidos) :-
    distancia_reta(Origem, Destino, H0),
    astar_laco([no(H0, 0, [Origem])], [], Destino, 0, CaminhoInv, Km, Expandidos),
    reverse(CaminhoInv, Caminho).

% O teste de objetivo e feito ao retirar o no da fronteira, nao ao gera-lo.
astar_laco([no(F, G, [Destino | R]) | _], _, Destino, N, [Destino | R], G, N) :- !,
    passo("  Fim: ~w sai da fronteira (g = ~d, f = ~1f) -> objetivo~n", [Destino, G, F]).
astar_laco([no(F, _, [Atual | _]) | Abertos], Fechados, Destino, N0, C, Km, N) :-
    memberchk(Atual, Fechados), !,
    passo("  --  ~w (f = ~1f) ja foi expandida: descartada~n", [Atual, F]),
    astar_laco(Abertos, Fechados, Destino, N0, C, Km, N).
astar_laco([no(FAtual, G, [Atual | R]) | Abertos], Fechados, Destino, N0, C, Km, N) :-
    N1 is N0 + 1,
    passo("  ~d. expande ~w~t~38|g = ~d~t~50|f = ~1f~n", [N1, Atual, G, FAtual]),
    Fechados1 = [Atual | Fechados],
    vizinhos_ordenados(Atual, Vizinhos),
    findall(no(F, G1, [V, Atual | R]),
            ( member(V-D, Vizinhos),
              \+ memberchk(V, Fechados1),
              G1 is G + D,
              distancia_reta(V, Destino, H),
              F is G1 + H ),
            Filhos),
    foldl(inserir_ordenado, Filhos, Abertos, Abertos1),
    astar_laco(Abertos1, Fechados1, Destino, N1, C, Km, N).

% Mantem a fronteira ordenada por F; em empate, o novo no vai depois.
% A lista e o 1o argumento de inserir/3 para o Prolog indexar e nao deixar pontos de escolha.
inserir_ordenado(No, Lista, NovaLista) :-
    inserir(Lista, No, NovaLista).

inserir([], No, [No]).
inserir([X | T], No, Resultado) :-
    X = no(FX, _, _),
    No = no(F, _, _),
    (   F < FX
    ->  Resultado = [No, X | T]
    ;   Resultado = [X | T1],
        inserir(T, No, T1)
    ).

% Busca de rotas entre cidades: BFS x A* (Willian Benevides e Gabriel Miyamoto).
% Uso: swipl src/rotas.pl  e depois  ajuda.

:- use_module(library(lists)).
:- use_module(library(apply)).


boas_vindas :-
    format("~n=== Busca de rotas entre cidades (BFS x A*) ===~n"),
    format("Digite  ajuda.  para ver os comandos disponiveis.~n~n").

ajuda :-
    format("~nComandos disponiveis:~n"),
    format("  cidades.                 lista as cidades do mapa~n"),
    format("  vizinhos(Cidade).        mostra as estradas que saem de Cidade~n"),
    format("  rota_bfs(O, D).          rota por busca em largura (menos trechos)~n"),
    format("  rota_astar(O, D).        rota por A* (menor distancia em km)~n"),
    format("  comparar(O, D).          compara BFS e A* lado a lado~n"),
    format("  passo_a_passo(O, D).     mostra cada no que o A* expande~n"),
    format("  verificar_heuristica.    checa se a heuristica e consistente~n"),
    format("  experimento.             roda BFS x A* em TODOS os pares de cidades~n"),
    format("  demo.                    executa os exemplos do README~n~n"),
    format("Predicados puros (para consultas diretas):~n"),
    format("  bfs(O, D, Caminho, Expandidos)~n"),
    format("  a_estrela(O, D, Caminho, Km, Expandidos)~n"),
    format("  distancia_reta(A, B, Km)   custo_caminho(Caminho, Km)~n~n").

cidades :-
    findall(C, cidade(C, _, _), Cs0),
    sort(Cs0, Cs),
    length(Cs, N),
    format("~nCidades no mapa (~d):~n", [N]),
    forall(member(C, Cs), format("  - ~w~n", [C])),
    findall(x, estrada(_, _, _), Es), length(Es, NE),
    format("~nTotal de estradas: ~d~n~n", [NE]).

vizinhos(Cidade) :-
    checar_cidade(Cidade),
    findall(V-Km, vizinho(Cidade, V, Km), L0),
    sort(L0, L),
    format("~nEstradas saindo de ~w:~n", [Cidade]),
    forall(member(V-Km, L),
           ( distancia_reta(Cidade, V, R),
             format("  -> ~w~t~30| ~d km (linha reta: ~1f km)~n", [V, Km, R]) )),
    format("~n").

rota_bfs(O, D) :-
    checar_cidade(O), checar_cidade(D),
    (   bfs(O, D, Caminho, Exp)
    ->  custo_caminho(Caminho, Km),
        length(Caminho, L), Trechos is L - 1,
        format("~n[BFS] ~w -> ~w~n", [O, D]),
        imprimir_caminho(Caminho),
        format("  Trechos: ~d | Distancia: ~d km | Nos expandidos: ~d~n~n",
               [Trechos, Km, Exp])
    ;   format("~nNao existe rota entre ~w e ~w.~n~n", [O, D])
    ).

rota_astar(O, D) :-
    checar_cidade(O), checar_cidade(D),
    (   a_estrela(O, D, Caminho, Km, Exp)
    ->  length(Caminho, L), Trechos is L - 1,
        distancia_reta(O, D, H0),
        format("~n[A*] ~w -> ~w~n", [O, D]),
        imprimir_caminho(Caminho),
        format("  Trechos: ~d | Distancia: ~d km | Nos expandidos: ~d~n",
               [Trechos, Km, Exp]),
        format("  Linha reta origem-destino: ~1f km (h inicial)~n~n", [H0])
    ;   format("~nNao existe rota entre ~w e ~w.~n~n", [O, D])
    ).

passo_a_passo(O, D) :-
    checar_cidade(O), checar_cidade(D),
    format("~n[A* passo a passo] ~w -> ~w~n", [O, D]),
    (   com_passos(a_estrela(O, D, Caminho, Km, Exp))
    ->  imprimir_caminho(Caminho),
        format("  Distancia: ~d km | Nos expandidos: ~d~n~n", [Km, Exp])
    ;   format("~nNao existe rota entre ~w e ~w.~n~n", [O, D])
    ).

imprimir_caminho(Caminho) :-
    atomic_list_concat(Caminho, ' -> ', Texto),
    format("  Caminho: ~w~n", [Texto]).

comparar(O, D) :-
    checar_cidade(O), checar_cidade(D),
    distancia_reta(O, D, H0),
    format("~n=== Comparacao: ~w -> ~w  (linha reta: ~1f km) ===~n~n", [O, D, H0]),
    format("~w~t~18|~w~t~27|~w~t~36|~w~t~48|~w~n",
           ['Algoritmo', 'Trechos', 'Km', 'Expandidos', 'Inferencias']),
    format("~`-t~62|~n"),
    forall(member(Alg, [bfs, a_estrela]),
           linha_comparacao(Alg, O, D)),
    format("~`-t~62|~n"),
    format("~nCaminhos encontrados:~n"),
    forall(member(Alg, [bfs, a_estrela]),
           ( executar(Alg, O, D, C, _, _, _),
             atomic_list_concat(C, ' -> ', T),
             nome_algoritmo(Alg, Nome),
             format("  ~w~t~18|~w~n", [Nome, T]) )),
    format("~n").

linha_comparacao(Alg, O, D) :-
    nome_algoritmo(Alg, Nome),
    (   executar(Alg, O, D, C, Km, Exp, Inf)
    ->  length(C, L), T is L - 1,
        format("~w~t~18|~d~t~27|~d~t~36|~d~t~48|~d~n", [Nome, T, Km, Exp, Inf])
    ;   format("~w~t~18|sem rota~n", [Nome])
    ).

executar(Alg, O, D, Caminho, Km, Exp, Inf) :-
    statistics(inferences, I0),
    rodar(Alg, O, D, Caminho, Km, Exp),
    statistics(inferences, I1),
    Inf is I1 - I0.

rodar(bfs, O, D, C, Km, Exp) :- bfs(O, D, C, Exp), custo_caminho(C, Km).
rodar(a_estrela, O, D, C, Km, Exp) :- a_estrela(O, D, C, Km, Exp).

nome_algoritmo(bfs,            'BFS').
nome_algoritmo(a_estrela,      'A*').

% BFS x A* em todos os pares de cidades.
experimento :-
    findall(C, cidade(C, _, _), Cs),
    findall(par(O, D), (member(O, Cs), member(D, Cs), O \== D), Pares),
    length(Pares, NP),
    findall(r(KB, KA, EB, EA),
            ( member(par(O, D), Pares),
              bfs(O, D, CB, EB), custo_caminho(CB, KB),
              a_estrela(O, D, _, KA, EA) ),
            Rs),
    include([r(KB, KA, _, _)]>>(KB > KA), Rs, Piores),
    length(Piores, NPiores),
    Pct is 100 * NPiores / NP,
    foldl([r(KB, KA, EB, EA), s(SB, SA, SEB, SEA), s(SB1, SA1, SEB1, SEA1)]>>
              ( SB1 is SB + KB, SA1 is SA + KA,
                SEB1 is SEB + EB, SEA1 is SEA + EA ),
          Rs, s(0, 0, 0, 0), s(TKB, TKA, TEB, TEA)),
    Extra is 100 * (TKB - TKA) / TKA,
    MEB is TEB / NP, MEA is TEA / NP,
    (   Piores == []
    ->  MaxExtra = 0
    ;   aggregate_all(max(Dif),
                      ( member(r(KB, KA, _, _), Piores), Dif is KB - KA ),
                      MaxExtra)
    ),
    format("~n=== Experimento: BFS x A* em todos os ~d pares de cidades ===~n~n", [NP]),
    format("  Pares em que a BFS achou rota MAIS LONGA que o A*: ~d (~1f%)~n",
           [NPiores, Pct]),
    format("  Distancia total somada  - BFS: ~d km | A*: ~d km (+~1f% na BFS)~n",
           [TKB, TKA, Extra]),
    format("  Maior diferenca em um unico par: ~d km~n", [MaxExtra]),
    format("  Media de nos expandidos - BFS: ~1f | A*: ~1f~n", [MEB, MEA]),
    format("  Pares em que o A* foi pior que a BFS em km: "),
    include([r(KB, KA, _, _)]>>(KA > KB), Rs, Erros),
    length(Erros, NErros),
    format("~d (esperado: 0, pois o A* e otimo)~n~n", [NErros]).

% A heuristica e consistente se nenhuma estrada for mais curta que a linha reta.
verificar_heuristica :-
    findall(A-B-Km-R,
            ( estrada(A, B, Km), distancia_reta(A, B, R), Km < R ),
            Violacoes),
    findall(x, estrada(_, _, _), Es), length(Es, NE),
    format("~nVerificando ~d estradas...~n", [NE]),
    (   Violacoes == []
    ->  format("OK: toda estrada >= linha reta. Heuristica consistente e admissivel.~n~n")
    ;   format("ATENCAO: estradas mais curtas que a linha reta:~n"),
        forall(member(A-B-Km-R, Violacoes),
               format("  ~w - ~w: ~d km < ~1f km~n", [A, B, Km, R])),
        format("~n"), fail
    ).

demo :-
    format("~n################ DEMONSTRACAO ################~n"),
    verificar_heuristica,
    rota_bfs(rio_de_janeiro, nova_friburgo),
    rota_astar(rio_de_janeiro, nova_friburgo),
    passo_a_passo(rio_de_janeiro, nova_friburgo),
    comparar(rio_de_janeiro, nova_friburgo),
    comparar(rio_de_janeiro, cabo_frio),
    comparar(macae, petropolis),
    comparar(paraty, campos_dos_goytacazes),
    experimento.

checar_cidade(C) :-
    (   atom(C), cidade(C, _, _)
    ->  true
    ;   format("~nCidade desconhecida: ~w. Use  cidades.  para ver a lista.~n~n", [C]),
        fail
    ).
