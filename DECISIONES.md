## ADR-01: Eliminación de duplicados, ordenamiento y manejo de copias en `mundo_chiquito/0`

* **Autor:** Alejandro Villamizar
* **Estado:** Aceptada
* **Predicados involucrados:** `compatibles/2`, `terna/3`, `mundo_chiquito/0`, `imprimir_lista/1`

### Contexto
El predicado `mundo_chiquito/0` debe imprimir todas las jugadas válidas (`terna(M, P, B)`) una por línea, ordenadas lexicográficamente y sin repeticiones[cite: 2]. Además, se deben respetar las copias disponibles: una carta `B` buscada en el mazo puede tener el mismo nombre que la carta `M` revelada desde la mano únicamente si dicha carta también existe en el mazo (`en_mazo/2`), mientras que el puente `P` y el buscado `B` nunca pueden ser la misma carta[cite: 2].

Si no se aplica ningún mecanismo de limpieza y se imprime directamente por *backtracking* sobre `terna/3`, pueden surgir dos problemas:
1. **Desorden:** Prolog genera soluciones en el orden en que los hechos fueron cargados en la base de conocimiento, no en orden alfabético[cite: 2].
2. **Aparición de duplicados:** Aunque en un mazo bien formado `terna/3` no genera repetidos por sí sola (ya que cada posición de la terna cumple un rol distinto), los duplicados aparecen dispersos a lo largo de toda la salida cuando la base de conocimiento contiene hechos repetidos en el catálogo (`duplicada/1`), en el mazo (`repetida_en_mazo/1`) o en la mano (`en_mano/1`)[cite: 3].

### Opciones consideradas

1. **Impresión directa mediante *backtracking* (`terna(M, P, B), format(...), fail`):**
   * *Ventajas:* No requiere almacenar todas las soluciones en memoria.
   * *Desventajas:* Imprime las ternas en el orden de carga de los hechos (incumpliendo el orden lexicográfico) y repite líneas si existen hechos duplicados en el archivo cargado[cite: 2].

2. **Recolectar con `setof/3`:**
   * *Ventajas:* Agrupa, ordena y elimina duplicados en un solo paso.
   * *Desventajas:* Si el mazo no tiene ninguna terna válida, `setof/3` falla (`false`), lo que obligaría a agregar una cláusula adicional (`; true`) para garantizar que `mundo_chiquito/0` siempre tenga éxito.

3. **Recolectar con `findall/3` y depurar con `sort/2`:**
   * *Ventajas:* `findall/3` devuelve una lista vacía `[]` sin fallar cuando no hay jugadas posibles; posteriormente, `sort/2` ordena las ternas `[M, P, B]` lexicográficamente (comparando elemento a elemento de izquierda a derecha) y elimina cualquier duplicado en un solo paso[cite: 2].
   * *Desventajas:* Requiere construir la lista completa en memoria antes de imprimir.

### Decisión
Se eligió la **Opción 3** (`findall/3` + `sort/2` + recorrido recursivo con `imprimir_lista/1`).

En cuanto al **manejo de copias**, la regla `terna(M, P, B)` lo resuelve estructuralmente sin necesidad de llevar contadores explícitos:
* **Entre `P` y `B`:** `compatibles(P, B)` exige `P \= B`, garantizando que nunca se intente usar la misma carta del mazo como puente y como objetivo al mismo tiempo[cite: 2].
* **Entre `M` y `B`:** Al consultar `en_mano(M)` y `en_mazo(B, _)` de forma independiente, Prolog permite que `M` y `B` compartan nombre solo cuando existe al menos una copia de esa carta en la mano y otra registrada en el mazo[cite: 2]. Si la carta solo estuviera en la mano, `en_mazo(B, _)` falla para `B = M`.

### Consecuencias
* **Positivas:** Se garantiza una salida determinista, limpia, ordenada alfabéticamente y libre de repetidos incluso ante archivos de mazo con hechos redundantes[cite: 2]. Asimismo, `mundo_chiquito/0` siempre termina con éxito (`true`), incluso con mazos sin jugadas.
* **Negativas:** Si en un mazo inválido existiera un hecho con cero copias (`en_mazo(carta, 0)`), `en_mazo(P, _)` lo consideraría disponible a menos que se valide previamente con `mazo_valido/0` o se exija `Copias > 0`[cite: 3].
