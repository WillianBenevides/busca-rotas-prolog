% Algoritmos de busca: BFS e A*.
% Caminhos ficam invertidos durante a busca e sao revertidos no final.

:- module(busca, [
       vizinho/3,
       distancia_reta/3,
       custo_caminho/2,
       bfs/4,
       a_estrela/5,
       com_passos/1
   ]).

:- use_module(mapa).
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
