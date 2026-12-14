:- ensure_loaded('mazos/mitakihara.pl').

% terna(?M, ?P, ?B)
% Verdadero si M está en la mano, P está en el mazo y es compatible con M, y B está en el mazo y es compatible con P.
terna(M, P, B) :-
    en_mano(M),
    en_mazo(P, _),
    compatibles(M, P),
    en_mazo(B, _),
    compatibles(P, B).

% mundo_chiquito
% Imprime todas las ternas válidas posibles, una por línea, separadas por un espacio, sin repetidos y en orden lexicográfico. Siempre tiene éxito.
mundo_chiquito :-
    findall([X, Y, Z], terna(X, Y, Z), Cruda),
    sort(Cruda, UnicasOrdenadas),
    imprimir_lista(UnicasOrdenadas).

% imprimir_lista(+Ternas)
% Predicado auxiliar que imprime cada terna [M, P, B] en una línea.
imprimir_lista([]).
imprimir_lista([[X, Y, Z] | Resto]) :-
    format('~w ~w ~w~n', [X, Y, Z]),
    imprimir_lista(Resto).

% puentes(+M, +B, -Ps)
% Ps es la lista ordenada y sin repetidos de los mostros del mazo que sirven de puente entre M y B.
puentes(M, B, Ps) :-
    findall(P, (en_mazo(P, _), compatibles(M, P), compatibles(P, B)), Cruda),
    sort(Cruda, Ps).

% cadena_minima(+X, +Y, -Cadena)
% Encuentra un camino mínimo de X a Y mediante búsqueda en anchura.
cadena_minima(X, Y, [X]) :-
    X == Y.
cadena_minima(X, Y, Cadena) :-
    X \== Y,
    findall(Nombre, mostro(Nombre, _, _, _), NombresCrudos),
    sort(NombresCrudos, Catalogo),
    memberchk(X, Catalogo),
    memberchk(Y, Catalogo),
    busqueda_anchura([[X]], Y, Catalogo, [X], CaminoInverso),
    reverse(CaminoInverso, Cadena).

% La cola contiene caminos invertidos y Visitados incluye nodos ya encolados.
busqueda_anchura([[Actual|CaminoInverso]|Cola], Destino, Catalogo,
                 Visitados, Camino) :-
    (   Actual == Destino
    ->  Camino = [Actual|CaminoInverso]
    ;   findall(Siguiente,
                ( member(Siguiente, Catalogo),
                  compatibles(Actual, Siguiente),
                  \+ memberchk(Siguiente, Visitados)
                ),
                SiguientesCrudos),
        sort(SiguientesCrudos, Siguientes),
        findall([Siguiente,Actual|CaminoInverso],
                member(Siguiente, Siguientes),
                CaminosNuevos),
        append(Cola, CaminosNuevos, ColaNueva),
        append(Visitados, Siguientes, VisitadosNuevos),
        busqueda_anchura(ColaNueva, Destino, Catalogo,
                         VisitadosNuevos, Camino)
    ).