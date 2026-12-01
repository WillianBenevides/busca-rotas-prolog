% Testes (plunit). Executar: swipl -g run_tests -t halt testes/testes.pl

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module('../src/mapa').
:- use_module('../src/busca').

:- begin_tests(grafo).

test(estradas_sao_simetricas) :-
    once(vizinho(niteroi, rio_de_janeiro, 17)),
    once(vizinho(rio_de_janeiro, niteroi, 17)).

test(toda_cidade_tem_estrada) :-
    forall(cidade(C, _, _), once(vizinho(C, _, _))).

test(estradas_ligam_cidades_existentes) :-
    forall(estrada(A, B, _), (cidade(A, _, _), cidade(B, _, _))).

test(custo_caminho) :-
    custo_caminho([rio_de_janeiro, niteroi, sao_goncalo], 29).

:- end_tests(grafo).

:- begin_tests(heuristica).

test(distancia_reta_zero_na_mesma_cidade) :-
    distancia_reta(petropolis, petropolis, D),
    D =:= 0.

test(distancia_reta_simetrica) :-
    distancia_reta(paraty, macae, D1),
    distancia_reta(macae, paraty, D2),
    abs(D1 - D2) < 1.0e-9.

test(distancia_reta_valor_plausivel) :-
    distancia_reta(rio_de_janeiro, cabo_frio, D),
    D > 112, D < 122.

test(heuristica_consistente) :-
    forall(( vizinho(N, M, C), cidade(Dest, _, _) ),
           ( distancia_reta(N, Dest, HN),
             distancia_reta(M, Dest, HM),
             HN =< C + HM + 1.0e-9 )).

:- end_tests(heuristica).

:- begin_tests(bfs).

test(origem_igual_destino) :-
    bfs(buzios, buzios, [buzios], 0).

test(vizinho_direto) :-
    bfs(rio_de_janeiro, niteroi, [rio_de_janeiro, niteroi], _).

test(menor_numero_de_trechos) :-
    bfs(rio_de_janeiro, nova_friburgo, C, _),
    length(C, 5).

% Compara a BFS com uma busca exaustiva.
test(bfs_minimiza_trechos_em_todos_os_pares) :-
    forall(( cidade(O, _, _), cidade(D, _, _) ),
           ( bfs(O, D, C, _), length(C, L),
             MaxTrechos is L - 2,
             \+ caminho_simples(O, D, MaxTrechos, _) )).

:- end_tests(bfs).

:- begin_tests(informadas).

test(a_estrela_exemplo_readme) :-
    a_estrela(rio_de_janeiro, nova_friburgo, C, 154, 11),
    C = [rio_de_janeiro, niteroi, sao_goncalo, itaborai,
         cachoeiras_de_macacu, nova_friburgo].

test(passo_a_passo_nao_altera_resultado) :-
    with_output_to(string(Saida),
                   com_passos(a_estrela(rio_de_janeiro, nova_friburgo, C, Km, Exp))),
    a_estrela(rio_de_janeiro, nova_friburgo, C, Km, Exp),
    once(sub_string(Saida, _, _, _, "expande")).

test(a_estrela_caminho_valido) :-
    a_estrela(paraty, campos_dos_goytacazes, C, Km, _),
    C = [paraty | _], last(C, campos_dos_goytacazes),
    custo_caminho(C, Km).

% Busca exaustiva: nenhum caminho e mais curto que o do A*.
test(a_estrela_otimo_em_todos_os_pares) :-
    forall(( cidade(O, _, _), cidade(D, _, _) ),
           ( a_estrela(O, D, _, KA, _),
             \+ caminho_mais_curto(O, D, [O], 0, KA) )).

test(a_estrela_expande_menos_em_media) :-
    aggregate_all(sum(EB), ( cidade(O, _, _), cidade(D, _, _), bfs(O, D, _, EB) ), SB),
    aggregate_all(sum(EA), ( cidade(O, _, _), cidade(D, _, _), a_estrela(O, D, _, _, EA) ), SA),
    SA < SB.

test(bfs_nunca_mais_curta_que_a_estrela) :-
    forall(( cidade(O, _, _), cidade(D, _, _) ),
           ( bfs(O, D, C, _), custo_caminho(C, KB),
             a_estrela(O, D, _, KA, _),
             KB >= KA )).

test(bfs_nao_e_otima_em_km) :-
    bfs(macae, petropolis, C, _), custo_caminho(C, 526),
    a_estrela(macae, petropolis, _, 260, _).

:- end_tests(informadas).

% Caminhos sem ciclos de O ate D com no maximo Max trechos.
caminho_simples(O, D, Max, C) :-
    Max >= 0,
    caminho_simples(O, D, [O], Max, Inv),
    reverse(Inv, C).
caminho_simples(D, D, Vis, _, Vis) :- !.
caminho_simples(A, D, Vis, Lim, C) :-
    Lim > 0, Lim1 is Lim - 1,
    vizinho(A, B, _), \+ memberchk(B, Vis),
    caminho_simples(B, D, [B | Vis], Lim1, C).

% Existe caminho sem ciclos de A ate D com custo menor que K?
caminho_mais_curto(D, D, _, G, K) :- !, G < K.
caminho_mais_curto(A, D, Vis, G, K) :-
    vizinho(A, B, C), \+ memberchk(B, Vis),
    G1 is G + C, G1 < K,
    caminho_mais_curto(B, D, [B | Vis], G1, K).
