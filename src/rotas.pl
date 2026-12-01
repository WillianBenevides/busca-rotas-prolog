% Busca de rotas entre cidades: BFS x A* (Willian Benevides e Gabriel Miyamoto).
% Uso: swipl src/rotas.pl  e depois  ajuda.

:- use_module(mapa).
:- use_module(busca).
:- use_module(library(lists)).
:- use_module(library(apply)).

:- initialization(boas_vindas).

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
