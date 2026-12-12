% Pruebas públicas del Proyecto 2 (CI-3661, Sep–Dic 2026).
%
% Uso: copia este archivo y la carpeta mazos/ del material a la raíz de su
% repositorio (junto a mundo_chiquito.pl) y ejecuta:
%     swipl -g run_tests -t halt pruebas_proyecto2.pl
%
% Que pasen todas NO garantiza la nota: hay pruebas privadas y se evalúan
% el diseño y las decisiones.
:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).

cargar_ejemplo :- cargar_mazo('mazos/mitakihara.pl').

cadena_valida([_]).
cadena_valida([A, B | R]) :- compatibles(A, B), cadena_valida([B | R]).

carta_del_catalogo(N) :- conjuro(N).
carta_del_catalogo(N) :- mostro(N, _, _, _).

:- begin_tests(carga, [setup(cargar_ejemplo)]).
test(carga_sin_errores)  :- errores_mazo(E), E == [].
test(catalogo)           :- aggregate_all(count, carta_del_catalogo(_), N), N =:= 18.
test(mazo_total)         :- aggregate_all(sum(K), en_mazo(_, K), T), T =:= 42.
test(mano, set(X == [kyubey, madoka])) :- en_mano(X).
:- end_tests(carga).

:- begin_tests(nucleo, [setup(cargar_ejemplo)]).
test(cantidad_ternas) :-
    findall(M-P-B, terna(M, P, B), L0), sort(L0, L), length(L, 8).
test(terna_con_copia, [nondet]) :- terna(kyubey, mami, kyubey).
test(sin_terna_reflexiva, fail) :- terna(madoka, madoka, _).
test(mundo_chiquito_ordenado) :-
    with_output_to(string(S), mundo_chiquito),
    split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    msort(Ls, Ord), sort(Ls, Unicas), Ls == Ord, Ls == Unicas,
    length(Ls, 8).
test(puentes_ordenados) :-
    puentes(madoka, homura, Ps), Ps == [mami].
:- end_tests(nucleo).

:- begin_tests(busqueda, [setup(cargar_ejemplo)]).
test(cadena_trivial)  :- cadena_minima(madoka, madoka, C), C == [madoka].
test(cadena_minima, [nondet]) :-
    cadena_minima(kyubey, walpurgis, C),
    C = [kyubey | _], last(C, walpurgis), cadena_valida(C),
    length(C, 4).
:- end_tests(busqueda).

:- begin_tests(validacion).
test(invalido) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    errores_mazo(E), length(E, 9),
    memberchk(copias_invalidas(kyubey, 4), E),
    memberchk(duplicada(madoka), E),
    memberchk(mano_no_mostro(contrato), E).
:- end_tests(validacion).

:- begin_tests(archivo, [setup(cargar_ejemplo)]).
test(ida_y_vuelta) :-
    findall(N-K, en_mazo(N, K), M1), msort(M1, S1),
    tmp_file(mazo, F), guardar_mazo(F), cargar_mazo(F),
    findall(N-K, en_mazo(N, K), M2), msort(M2, S2),
    S1 == S2, errores_mazo([]).
:- end_tests(archivo).

:- begin_tests(consultas, [setup(cargar_ejemplo)]).
test(cartas_operadores) :-
    cartas(nivel > 5 y no atributo = oscuridad, L),
    L == [kyoko, madoka, mami, oktavia, sayaka].
test(cartas_o) :- cartas(nivel = 1 o nivel = 12, L), L == [kyubey, walpurgis].
test(leer_ternas)  :- leer_consulta("ternas con kyubey", Q), Q == ternas(kyubey).
test(leer_cartas)  :-
    leer_consulta("cartas con nivel mayor que 5 y no atributo oscuridad", Q),
    Q == cartas(nivel > 5 y no atributo = oscuridad).
test(leer_precedencia) :-
    leer_consulta("cartas con nivel 1 o nivel 2 y atributo luz", Q),
    Q == cartas(nivel = 1 o (nivel = 2 y atributo = luz)).
test(leer_cuantas) :-
    leer_consulta("cuántas cartas con atributo luz", Q),
    Q == cuantas(atributo = luz).
test(leer_basura, fail) :- leer_consulta("dame todas las cartas", _).
:- end_tests(consultas).
