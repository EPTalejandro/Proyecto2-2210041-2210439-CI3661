Miembros:
Alejandro Villamizar 22-10439
Carlos Bisogno 22-10041

## Compilar y cargar

```sh
swipl -q -t halt -s mundo_chiquito.pl
```

## Correr

Iniciar SWI-Prolog con el proyecto cargado:

```sh
swipl -s mundo_chiquito.pl
```

Cargar un mazo y ejecutar una consulta:

```prolog
?- cargar_mazo('mazos/mazo_pokemon.pl').
?- mundo_chiquito.
?- cartas(nivel > 5, L).
```

## Probar

Ejecutar las pruebas:

```sh
swipl -g run_tests -t halt pruebas_proyecto2.pl
```
