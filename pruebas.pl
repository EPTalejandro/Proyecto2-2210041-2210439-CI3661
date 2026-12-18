% Pruebas unitarias
% Ejecutar con: swipl -g run_tests -t halt pruebas.pl

:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).

cargar_mitakihara :- cargar_mazo('mazos/mitakihara.pl').
cargar_pokemon    :- cargar_mazo('mazos/mazo_pokemon.pl').

cadena_valida([_]).
cadena_valida([A, B | Resto]) :-
    compatibles(A, B),
    cadena_valida([B | Resto]).

:- begin_tests(nucleo, [setup(cargar_mitakihara)]).

test(compatibles_no_reflexivo, fail) :-
    compatibles(madoka, madoka).

test(compatibles_simetrico, [nondet]) :-
    compatibles(madoka, mami),
    compatibles(mami, madoka).

test(terna_con_copia, [nondet]) :-
    terna(kyubey, mami, kyubey).

test(sin_terna_reflexiva, fail) :-
    terna(madoka, madoka, _).

test(mundo_chiquito_ordenado_sin_repetidos) :-
    with_output_to(string(S), mundo_chiquito),
    split_string(S, "\n", "", Lineas0),
    exclude(==(""), Lineas0, Lineas),
    msort(Lineas, Ordenadas),
    sort(Lineas, Unicas),
    Lineas == Ordenadas,
    Lineas == Unicas,
    length(Lineas, 8).

test(puentes_ordenados) :-
    puentes(madoka, homura, Ps),
    Ps == [mami],
    puentes(madoka, walpurgis, SinPuente),
    SinPuente == [].

:- end_tests(nucleo).

:- begin_tests(mazo_propio, [setup(cargar_pokemon)]).

test(pokemon_valido) :-
    mazo_valido,
    errores_mazo(Es),
    Es == [].

test(pokemon_minimo_ternas) :-
    findall(M-P-B, terna(M, P, B), Cruda),
    sort(Cruda, Unicas),
    length(Unicas, N),
    N >= 6.

:- end_tests(mazo_propio).

:- begin_tests(busqueda, [setup(cargar_mitakihara)]).

test(cadena_trivial_valida) :-
    cadena_minima(madoka, madoka, C),
    C == [madoka].

test(cadena_trivial_no_mostro_falla, fail) :-
    cadena_minima(mundo_chiquito, mundo_chiquito, _).

test(cadena_trivial_inexistente_falla, fail) :-
    cadena_minima(inexistente, inexistente, _).

test(cadena_minima_multi_salto, [nondet]) :-
    cadena_minima(kyubey, walpurgis, C),
    C = [kyubey | _],
    last(C, walpurgis),
    cadena_valida(C),
    length(C, 4).

test(cadena_sin_camino_falla, fail) :-
    retractall(mostro(_, _, _, _)),
    assertz(mostro(a, 1, luz, 100)),
    assertz(mostro(b, 2, fuego, 200)),
    cadena_minima(a, b, _).

:- end_tests(busqueda).

:- begin_tests(validacion).

test(todos_los_errores_de_validacion) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    \+ mazo_valido,
    errores_mazo(E),
    E == [
        desconocida(sayaka),
        duplicada(madoka),
        mano_no_mostro(contrato),
        repetida_en_mazo(mami),
        atributo_invalido(homura, tiempo),
        copias_invalidas(homura, 0),
        copias_invalidas(kyubey, 4),
        nivel_invalido(walpurgis, 13),
        poder_invalido(kyubey, 75)
    ].

:- end_tests(validacion).

:- begin_tests(archivo, [setup(cargar_mitakihara)]).

test(ida_y_vuelta_guardar_cargar) :-
    findall(mostro(N, Niv, Atr, Pod), mostro(N, Niv, Atr, Pod), CatM1),
    findall(conjuro(N), conjuro(N), CatC1),
    findall(N-K, en_mazo(N, K), Mazo1),
    findall(N, en_mano(N), Mano1),
    msort(CatM1, SCatM1), msort(CatC1, SCatC1),
    msort(Mazo1, SMazo1), msort(Mano1, SMano1),
    tmp_file(mazo, Archivo),
    guardar_mazo(Archivo),
    cargar_mazo(Archivo),
    findall(mostro(N, Niv, Atr, Pod), mostro(N, Niv, Atr, Pod), CatM2),
    findall(conjuro(N), conjuro(N), CatC2),
    findall(N-K, en_mazo(N, K), Mazo2),
    findall(N, en_mano(N), Mano2),
    msort(CatM2, SCatM2), msort(CatC2, SCatC2),
    msort(Mazo2, SMazo2), msort(Mano2, SMano2),
    SCatM1 == SCatM2,
    SCatC1 == SCatC2,
    SMazo1 == SMazo2,
    SMano1 == SMano2,
    mazo_valido.

:- end_tests(archivo).

:- begin_tests(consultas, [setup(cargar_mitakihara)]).

test(cartas_operadores_y_comparadores) :-
    cartas(nivel > 5 y no atributo = oscuridad, L1),
    L1 == [kyoko, madoka, mami, oktavia, sayaka],
    cartas(nivel < 4, L2),
    L2 == [kyubey, nagisa],
    cartas(nivel >= 8, L3),
    L3 == [madoka, oktavia, walpurgis],
    cartas(poder =< 0, L4),
    L4 == [kyubey],
    cartas(nivel \= 1, L5),
    length(L5, 14).

test(cartas_comparacion_sin_sentido) :-
    cartas(atributo > luz, L1),
    L1 == [],
    cartas(nivel > luz, L2),
    L2 == [].

test(leer_precedencia_no_y_o) :-
    leer_consulta("cartas con nivel 1 o nivel 2 y no atributo luz", Q1),
    Q1 == cartas(nivel = 1 o (nivel = 2 y no atributo = luz)),
    leer_consulta("cartas con no nivel 1 y atributo luz o poder 2500", Q2),
    Q2 == cartas((no nivel = 1 y atributo = luz) o poder = 2500).

test(leer_formas_y_normalizacion) :-
    leer_consulta("ternas con kyubey", Q1),
    Q1 == ternas(kyubey),
    leer_consulta("puentes de madoka a homura", Q2),
    Q2 == puentes(madoka, homura),
    leer_consulta("cadena de kyubey a walpurgis", Q3),
    Q3 == cadena(kyubey, walpurgis),
    leer_consulta("  CUÁNTAS   cartas con   ATRIBUTO luz o atributo agua ", Q4),
    Q4 == cuantas(atributo = luz o atributo = agua),
    leer_consulta("cuantas cartas con nivel mayor que 5", Q5),
    Q5 == cuantas(nivel > 5).

test(leer_consulta_invalida, fail) :-
    leer_consulta("dame todas las cartas", _).

:- end_tests(consultas).
