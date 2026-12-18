## ADR-01: Eliminación de duplicados, ordenamiento y manejo de copias en `mundo_chiquito/0`

* **Autor:** Alejandro Villamizar
* **Estado:** Aceptada
* **Predicados involucrados:** `compatibles/2`, `terna/3`, `mundo_chiquito/0`, `imprimir_lista/1`

### Contexto
El predicado `mundo_chiquito/0` debe imprimir todas las jugadas válidas (`terna(M, P, B)`) una por línea, ordenadas lexicográficamente y sin repeticiones. Además, se deben respetar las copias disponibles: una carta `B` buscada en el mazo puede tener el mismo nombre que la carta `M` revelada desde la mano únicamente si dicha carta también existe en el mazo (`en_mazo/2`), mientras que el puente `P` y el buscado `B` nunca pueden ser la misma carta.

Si no se aplica ningún mecanismo de limpieza y se imprime directamente por *backtracking* sobre `terna/3`, pueden surgir dos problemas:
1. **Desorden:** Prolog genera soluciones en el orden en que los hechos fueron cargados en la base de conocimiento, no en orden alfabético.
2. **Aparición de duplicados:** Aunque en un mazo bien formado `terna/3` no genera repetidos por sí sola (ya que cada posición de la terna cumple un rol distinto), los duplicados aparecen dispersos a lo largo de toda la salida cuando la base de conocimiento contiene hechos repetidos en el catálogo (`duplicada/1`), en el mazo (`repetida_en_mazo/1`) o en la mano (`en_mano/1`).

### Opciones consideradas

1. **Impresión directa mediante *backtracking* (`terna(M, P, B), format(...), fail`):**
   * *Ventajas:* No requiere almacenar todas las soluciones en memoria.
   * *Desventajas:* Imprime las ternas en el orden de carga de los hechos (incumpliendo el orden lexicográfico) y repite líneas si existen hechos duplicados en el archivo cargado.

2. **Recolectar con `setof/3`:**
   * *Ventajas:* Agrupa, ordena y elimina duplicados en un solo paso.
   * *Desventajas:* Si el mazo no tiene ninguna terna válida, `setof/3` falla (`false`), lo que obligaría a agregar una cláusula adicional (`; true`) para garantizar que `mundo_chiquito/0` siempre tenga éxito.

3. **Recolectar con `findall/3` y depurar con `sort/2`:**
   * *Ventajas:* `findall/3` devuelve una lista vacía `[]` sin fallar cuando no hay jugadas posibles; posteriormente, `sort/2` ordena las ternas `[M, P, B]` lexicográficamente (comparando elemento a elemento de izquierda a derecha) y elimina cualquier duplicado en un solo paso.
   * *Desventajas:* Requiere construir la lista completa en memoria antes de imprimir.

### Decisión
Se eligió la **Opción 3** (`findall/3` + `sort/2` + recorrido recursivo con `imprimir_lista/1`).

En cuanto al **manejo de copias**, la regla `terna(M, P, B)` lo resuelve estructuralmente sin necesidad de llevar contadores explícitos:
* **Entre `P` y `B`:** `compatibles(P, B)` exige `P \= B`, garantizando que nunca se intente usar la misma carta del mazo como puente y como objetivo al mismo tiempo.
* **Entre `M` y `B`:** Al consultar `en_mano(M)` y `en_mazo(B, _)` de forma independiente, Prolog permite que `M` y `B` compartan nombre solo cuando existe al menos una copia de esa carta en la mano y otra registrada en el mazo. Si la carta solo estuviera en la mano, `en_mazo(B, _)` falla para `B = M`.

### Consecuencias
* **Positivas:** Se garantiza una salida determinista, limpia, ordenada alfabéticamente y libre de repetidos incluso ante archivos de mazo con hechos redundantes. Asimismo, `mundo_chiquito/0` siempre termina con éxito (`true`), incluso con mazos sin jugadas.
* **Negativas:** Si en un mazo inválido existiera un hecho con cero copias (`en_mazo(carta, 0)`), `en_mazo(P, _)` lo consideraría disponible a menos que se valide previamente con `mazo_valido/0` o se exija `Copias > 0`.

## ADR-02: Recolección de errores de validación

* **Autor:** Carlos Bisogno
* **Estado:** Aceptada
* **Predicados involucrados:** `errores_mazo/1`, `error_mazo/1`, `carta_catalogo/1`, `mazo_valido/0`

### Contexto
`errores_mazo/1` debe informar todos los errores del catálogo, el mazo y la mano en una lista ordenada con `sort/2`. La validación debe seguir reuniendo errores aunque encuentre varios problemas en un mismo archivo, incluidos hechos repetidos y valores inválidos. Por ejemplo, una carta puede tener un atributo inválido y aparecer varias veces en el mazo.

También hay que decidir cómo expresar que un dato no pertenece al catálogo o que un valor no cumple una restricción. En Prolog, la negación como fallo (`\+ Meta`) tiene sentido para esas comprobaciones bajo la hipótesis de mundo cerrado: si `Meta` no puede probarse con los hechos actuales, se considera falso para esta validación.

### Opciones consideradas

1. **Imprimir cada error al encontrarlo:**
   * *Ventajas:* No requiere construir una lista intermedia.
   * *Desventajas:* No permite devolver la lista ordenada que exige la interfaz; además, la salida queda ligada al orden de los hechos y cuesta deduplicar errores.

2. **Recolectar las soluciones con `findall/3` y luego aplicar `sort/2`:**
   * *Ventajas:* `findall/3` explora todas las soluciones de `error_mazo/1` y las reúne en una lista, incluso si hay cero errores, caso en el que produce `[]`. Después, `sort/2` ordena la lista y elimina errores idénticos generados por hechos duplicados.
   * *Desventajas:* Se almacenan todos los errores intermedios antes de ordenarlos.

3. **Recolectar con `setof/3`:**
   * *Ventajas:* Ordena y elimina duplicados mientras agrupa las soluciones.
   * *Desventajas:* Falla si no encuentra errores, por lo que `errores_mazo/1` necesitaría un caso adicional para devolver `[]`. Además, el agrupamiento por variables libres puede complicar la recolección conjunta de todos los tipos de error.

### Decisión
Se eligió la **Opción 2**. `error_mazo/1` describe cada tipo de error como una regla; `findall(Error, error_mazo(Error), ErroresCrudos)` reúne todas sus soluciones sin que un tipo de error o una variable auxiliar agrupe por separado los resultados. Finalmente, `sort(ErroresCrudos, Errores)` cumple el orden requerido y evita repetir el mismo término de error.

La negación se usa para comprobar que una condición válida no se cumple:
* En `copias_invalidas/2`, `\+` niega que las copias sean un entero entre 1 y 3.
* En `desconocida/1`, `\+ carta_catalogo(Nombre)` verifica que el nombre usado por el mazo o la mano no esté definido como mostro ni conjuro.
* En `nivel_invalido/2` y `poder_invalido/2`, se niega que el valor satisfaga su rango o múltiplo permitido.
* En `atributo_invalido/2`, se niega que el atributo pertenezca a la lista permitida.

Estas negaciones se aplican después de obtener los valores desde hechos del catálogo, el mazo o la mano, de modo que sus argumentos están instanciados. La negación como fallo sería insegura si se usara con variables libres para intentar enumerar lo que no existe: por ejemplo, `\+ carta_catalogo(Nombre)` con `Nombre` sin instanciar no genera todos los nombres desconocidos, sino que falla si existe cualquier carta en el catálogo. También depende de la hipótesis de mundo cerrado; si el catálogo está incompleto o los hechos todavía no se han cargado, podría clasificar como desconocida una carta que sí existe en el archivo pendiente de carga.

### Consecuencias
* **Positivas:** Se devuelven todos los tipos de error en una sola lista, ordenada y sin términos duplicados. Un mazo sin errores produce `[]`, y `mazo_valido/0` puede definirse directamente comprobando `errores_mazo([])`.
* **Negativas:** La lista completa se mantiene en memoria, y la validación presupone que los hechos actuales constituyen toda la base conocida al momento de llamar a `errores_mazo/1`.

## ADR-03: Precedencia y análisis de las consultas en español

* **Autor:** Carlos Bisogno
* **Estado:** Aceptada
* **Predicados involucrados:** `leer_consulta/2`, `consulta//1`, `condicion_o//1`, `condicion_y//1`, `condicion_no//1`, `cartas/2`

### Contexto
`leer_consulta/2` debe reconocer consultas en español y convertir sus condiciones al mismo tipo de término que recibe `cartas/2`. Las condiciones pueden combinarse con `no`, `y` y `o`; la negación debe ligar más fuerte que la conjunción, y la conjunción más fuerte que la disyunción. La gramática no necesita admitir paréntesis.

El analizador también debe tolerar mayúsculas, espacios adicionales y las formas `cuántas` y `cuantas`. Una gramática recursiva por la izquierda no es apropiada para el análisis descendente de `phrase/2`, porque puede entrar en recursión antes de consumir tokens.

### Opciones consideradas

1. **Analizar directamente los caracteres del texto con una DCG:**
   * *Ventajas:* La DCG trabajaría directamente sobre la cadena y podría reconocer el texto sin una fase previa de tokenización.
   * *Desventajas:* La gramática tendría que resolver allí mismo los espacios, las mayúsculas, los números y las variantes con tilde, haciendo más complejas las reglas.

2. **Normalizar y tokenizar el texto, y luego analizar los tokens con una DCG por niveles de precedencia:**
   * *Ventajas:* La DCG trabaja con palabras y números ya normalizados; separar disyunción, conjunción, negación y condiciones simples refleja directamente la precedencia requerida.
   * *Desventajas:* Requiere una etapa de conversión de texto a tokens antes de llamar a `phrase/2`.

3. **Usar una sola regla recursiva para combinar condiciones de izquierda a derecha:**
   * *Ventajas:* La gramática tendría menos niveles.
   * *Desventajas:* No expresaría de forma fiable la precedencia de `no`, `y` y `o`; si la regla es recursiva por la izquierda, `phrase/2` no avanzaría en la entrada antes de volver a llamarse.

### Decisión
Se eligió la **Opción 2**. `leer_consulta/2` convierte el texto a minúsculas, separa las palabras con `split_string/4` y convierte cada token numérico a número. Después, `phrase/2` analiza la lista completa de tokens con la DCG.

La precedencia se representa mediante niveles separados: `condicion_o//1` combina expresiones de `condicion_y//1`; esta combina expresiones de `condicion_no//1`; y la negación se aplica antes de las condiciones simples. Así, por ejemplo, `nivel 1 o nivel 2 y atributo luz` produce `nivel = 1 o (nivel = 2 y atributo = luz)`, coincidiendo con los operadores declarados `no` (900), `y` (950) y `o` (960). Las reglas recursivas consumen primero el token `o`, `y` o `no` antes de continuar, por lo que no hay recursión por la izquierda. `phrase/2` exige consumir toda la entrada y `once/1` devuelve una única interpretación.

### Consecuencias
* **Positivas:** La precedencia se mantiene explícita, la DCG produce términos directamente utilizables por `cartas/2` y las variantes de mayúsculas, espacios y tilde se manejan antes del análisis.
* **Negativas:** La gramática reconoce únicamente las formas y palabras definidas; agregar sintaxis como paréntesis requiere extender sus reglas y probar de nuevo la precedencia.
