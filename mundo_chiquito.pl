:- dynamic mostro/4, conjuro/1, en_mazo/2, en_mano/1.
:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).
:- ensure_loaded('mazos/mitakihara.pl').

% terna(?M, ?P, ?B)
% Verdadero si M está en la mano, P está en el mazo y es compatible con M, y B está en el mazo y es compatible con P.
terna(M, P, B) :-
    en_mano(M),
    mostro(M, _, _, _),
    en_mazo(P, _),
    compatibles(M, P),
    en_mazo(B, _),
    compatibles(P, B).

% compatibles(?A, ?B)
% Dos mostros son compatibles si comparten exactamente una característica y son distintos.
compatibles(A, B) :-
    mostro(A, NivelA, AtributoA, PoderA),
    mostro(B, NivelB, AtributoB, PoderB),
    A \== B,
    exactamente_una_caracteristica(
        NivelA, AtributoA, PoderA,
        NivelB, AtributoB, PoderB
    ).

exactamente_una_caracteristica(NivelA, AtributoA, PoderA,
                               NivelB, AtributoB, PoderB) :-
    NivelA == NivelB,
    AtributoA \== AtributoB,
    PoderA \== PoderB.
exactamente_una_caracteristica(NivelA, AtributoA, PoderA,
                               NivelB, AtributoB, PoderB) :-
    NivelA \== NivelB,
    AtributoA == AtributoB,
    PoderA \== PoderB.
exactamente_una_caracteristica(NivelA, AtributoA, PoderA,
                               NivelB, AtributoB, PoderB) :-
    NivelA \== NivelB,
    AtributoA \== AtributoB,
    PoderA == PoderB.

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
% Encuentra un camino minimo de X a Y mediante búsqueda en anchura.
cadena_minima(X, Y, Cadena) :-
    (   X == Y
    ->  nonvar(X),
        once(mostro(X, _, _, _)),
        Cadena = [X]
    ;   findall(Nombre, mostro(Nombre, _, _, _), NombresCrudos),
        sort(NombresCrudos, Catalogo),
        memberchk(X, Catalogo),
        memberchk(Y, Catalogo),
        busqueda_anchura([[X]], Y, Catalogo, [X], CaminoInverso),
        reverse(CaminoInverso, Cadena)
    ).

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

% errores_mazo(-Errores)
% Reúne y ordena sin repetidos todos los errores del catálogo, el mazo y la mano.
errores_mazo(Errores) :-
    findall(Error, error_mazo(Error), ErroresCrudos),
    sort(ErroresCrudos, Errores).

% mazo_valido
% Tiene éxito si la base de conocimiento no contiene errores.
mazo_valido :-
    errores_mazo([]).

error_mazo(copias_invalidas(Nombre, Copias)) :-
    en_mazo(Nombre, Copias),
    \+ (integer(Copias), Copias >= 1, Copias =< 3).
error_mazo(repetida_en_mazo(Nombre)) :-
    en_mazo(Nombre, _),
    findall(Copias, en_mazo(Nombre, Copias), CopiasEnMazo),
    length(CopiasEnMazo, Cantidad),
    Cantidad >= 2.
error_mazo(desconocida(Nombre)) :-
    (   en_mazo(Nombre, _)
    ;   en_mano(Nombre)
    ),
    \+ carta_catalogo(Nombre).
error_mazo(mano_no_mostro(Nombre)) :-
    en_mano(Nombre),
    conjuro(Nombre).
error_mazo(duplicada(Nombre)) :-
    carta_catalogo(Nombre),
    findall(1, carta_catalogo(Nombre), Definiciones),
    length(Definiciones, Cantidad),
    Cantidad >= 2.
error_mazo(nivel_invalido(Nombre, Nivel)) :-
    mostro(Nombre, Nivel, _, _),
    \+ (integer(Nivel), Nivel >= 1, Nivel =< 12).
error_mazo(poder_invalido(Nombre, Poder)) :-
    mostro(Nombre, _, _, Poder),
    \+ (integer(Poder), Poder >= 0, 0 is Poder mod 50).
error_mazo(atributo_invalido(Nombre, Atributo)) :-
    mostro(Nombre, _, Atributo, _),
    \+ memberchk(Atributo, [agua, fuego, viento, tierra, luz, oscuridad, divino]).

carta_catalogo(Nombre) :-
    mostro(Nombre, _, _, _).
carta_catalogo(Nombre) :-
    conjuro(Nombre).

% cargar_mazo(+Archivo)
% Reemplaza la base de cartas actual con los hechos del archivo indicado.
cargar_mazo(Archivo) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    setup_call_cleanup(
        open(Archivo, read, Stream, [encoding(utf8)]),
        leer_hechos_mazo(Stream),
        close(Stream)
    ).

leer_hechos_mazo(Stream) :-
    read(Stream, Hecho),
    (   Hecho == end_of_file
    ->  true
    ;   validar_hecho_mazo(Hecho),
        assertz(Hecho),
        leer_hechos_mazo(Stream)
    ).

validar_hecho_mazo(Hecho) :-
    (   nonvar(Hecho),
        functor(Hecho, Nombre, Aridad),
        memberchk(Nombre/Aridad,
                  [mostro/4, conjuro/1, en_mazo/2, en_mano/1])
    ->  true
    ;   throw(error(domain_error(hecho_de_mazo, Hecho), cargar_mazo/1))
    ).

% guardar_mazo(+Archivo)
% Escribe los hechos actuales para que puedan volver a cargarse sin pérdida.
guardar_mazo(Archivo) :-
    findall(Hecho, hecho_mazo(Hecho), Hechos),
    setup_call_cleanup(
        open(Archivo, write, Stream, [encoding(utf8)]),
        escribir_hechos_mazo(Stream, Hechos),
        close(Stream)
    ).

hecho_mazo(mostro(Nombre, Nivel, Atributo, Poder)) :-
    mostro(Nombre, Nivel, Atributo, Poder).
hecho_mazo(conjuro(Nombre)) :-
    conjuro(Nombre).
hecho_mazo(en_mazo(Nombre, Copias)) :-
    en_mazo(Nombre, Copias).
hecho_mazo(en_mano(Nombre)) :-
    en_mano(Nombre).

escribir_hechos_mazo(Stream, Hechos) :-
    (   Hechos = []
    ->  true
    ;   Hechos = [Hecho|Resto],
        write_term(Stream, Hecho, [quoted(true), fullstop(true), nl(true)]),
        escribir_hechos_mazo(Stream, Resto)
    ).

% cartas(+Condicion, -Nombres)
% Devuelve ordenados y sin repeticiones los mostros que cumplen la condición.
cartas(Condicion, Nombres) :-
    findall(Nombre,
            ( mostro(Nombre, Nivel, Atributo, Poder),
              cumple_condicion(Nivel, Atributo, Poder, Condicion)
            ),
            NombresCrudos),
    sort(NombresCrudos, Nombres).

cumple_condicion(Nivel, Atributo, Poder, no(Condicion)) :-
    \+ cumple_condicion(Nivel, Atributo, Poder, Condicion).
cumple_condicion(Nivel, Atributo, Poder, Izquierda y Derecha) :-
    cumple_condicion(Nivel, Atributo, Poder, Izquierda),
    cumple_condicion(Nivel, Atributo, Poder, Derecha).
cumple_condicion(Nivel, Atributo, Poder, Izquierda o Derecha) :-
    (   cumple_condicion(Nivel, Atributo, Poder, Izquierda)
    ;   cumple_condicion(Nivel, Atributo, Poder, Derecha)
    ).
cumple_condicion(Nivel, Atributo, Poder, Condicion) :-
    nonvar(Condicion),
    Condicion =.. [Operador, Caracteristica, Valor],
    valor_caracteristica(Caracteristica, Nivel, Atributo, Poder, Actual),
    evaluar_comparacion(Operador, Actual, Valor).

evaluar_comparacion(Operador, Actual, Valor) :-
    (   memberchk(Operador, [<, >, =<, >=])
    ->  number(Actual),
        number(Valor),
        call(Operador, Actual, Valor)
    ;   memberchk(Operador, [=, \=]),
        call(Operador, Actual, Valor)
    ).

valor_caracteristica(nivel, Nivel, _, _, Nivel).
valor_caracteristica(atributo, _, Atributo, _, Atributo).
valor_caracteristica(poder, _, _, Poder, Poder).

% leer_consulta(+Texto, -Consulta)
% Analiza consultas en español mediante una DCG sobre tokens normalizados.
leer_consulta(Texto, Consulta) :-
    string_lower(Texto, Minusculas),
    split_string(Minusculas, " \t\n\r", " \t\n\r", Palabras),
    convertir_tokens(Palabras, Tokens),
    once(phrase(consulta(Consulta), Tokens)).

convertir_tokens([], []).
convertir_tokens([Palabra|Palabras], [Token|Tokens]) :-
    (   number_string(Numero, Palabra)
    ->  Token = Numero
    ;   atom_string(Token, Palabra)
    ),
    convertir_tokens(Palabras, Tokens).

consulta(ternas(Nombre)) -->
    [ternas, con],
    nombre_carta(Nombre).
consulta(puentes(Desde, Hasta)) -->
    [puentes, de],
    nombre_carta(Desde),
    [a],
    nombre_carta(Hasta).
consulta(cadena(Desde, Hasta)) -->
    [cadena, de],
    nombre_carta(Desde),
    [a],
    nombre_carta(Hasta).
consulta(cartas(Condicion)) -->
    [cartas, con],
    condicion(Condicion).
consulta(cuantas(Condicion)) -->
    [cuantas, cartas, con],
    condicion(Condicion).
consulta(cuantas(Condicion)) -->
    [cuántas, cartas, con],
    condicion(Condicion).

nombre_carta(Nombre) -->
    [Nombre],
    { atom(Nombre) }.

condicion(Condicion) -->
    condicion_o(Condicion).

condicion_o(Izquierda o Derecha) -->
    condicion_y(Izquierda),
    [o],
    condicion_o(Derecha).
condicion_o(Condicion) -->
    condicion_y(Condicion).

condicion_y(Izquierda y Derecha) -->
    condicion_no(Izquierda),
    [y],
    condicion_y(Derecha).
condicion_y(Condicion) -->
    condicion_no(Condicion).

condicion_no(no Condicion) -->
    [no],
    condicion_no(Condicion).
condicion_no(Condicion) -->
    condicion_simple(Condicion).

condicion_simple(Caracteristica > Valor) -->
    caracteristica(Caracteristica),
    [mayor, que],
    valor_condicion(Valor).
condicion_simple(Caracteristica < Valor) -->
    caracteristica(Caracteristica),
    [menor, que],
    valor_condicion(Valor).
condicion_simple(Caracteristica = Valor) -->
    caracteristica(Caracteristica),
    valor_condicion(Valor).

caracteristica(nivel) --> [nivel].
caracteristica(atributo) --> [atributo].
caracteristica(poder) --> [poder].

valor_condicion(Valor) -->
    [Valor],
    { atom(Valor) ; number(Valor) }.