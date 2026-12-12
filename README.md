# Compilador de Calculadora de Programador de 8 Bits (TAC)

Proyecto de diseño e implementación de un compilador para una calculadora de programador de 8 bits con arquitectura **Flex → Bison → Análisis Semántico → Código de Tres Direcciones (TAC) Tipado**, ambientado en la terminología alomántica de *Nacidos de la Bruma (Mistborn)*.

---

### Diccionario de Sintaxis

| Elemento | Sintaxis / Símbolo | Ejemplo |
| :--- | :--- | :--- | 
| Entero con signo (`signed`) | `pulso` | `pulso empuje <- -10;` |
| Entero sin signo (`unsigned`) | `reserva` | `reserva viales <- 0x0F;` |
| Asignación | `=` | `viales = viales + 5;` |
| Operaciones aritméticas | `+`, `-` | `empuje <- empuje - 2;` |
| AND bit a bit | `alear` | `viales <- empuje alear 0x0F;` |
| OR bit a bit | `mezclar` | `viales <- empuje mezclar viales;` |
| XOR bit a bit | `desviar` | `viales <- viales desviar 0xFF;` |
| Definición de etiqueta | `ancla <ID>:` | `ancla CICLO:` |
| Salto incondicional | `saltar <ID>;` | `saltar CICLO;` |
| Salto condicional | `si (<cond>) saltar <ID>;` | `si (viales > 0) saltar CICLO;` |
| Comentarios | `//` | `// Reserva de peltre` |
| Fin de sentencia | `;` | `reserva total;` |


## Estructura del proyecto

| Archivo | Descripción |
|---|---|
| `scanner.l` | Analizador léxico implementado con Flex. |
| `parser.y` | Gramática y analizador sintáctico implementados con Bison. |
| `compilador.h` | Declaraciones y estructuras generales del compilador. |
| `semantica.h` / `semantica.c` | Implementación de las reglas y validaciones semánticas. |
| `tabla.h` / `tabla.c` | Gestión de la tabla de símbolos, etiquetas y saltos. |
| `tac.h` / `tac.c` | Generación de código intermedio de tres direcciones (TAC) y temporales. |
| `pruebas/` | Archivos de prueba para verificar el funcionamiento del compilador. |

## Pruebas de funcionamiento

La carpeta `pruebas/` contiene los siguientes archivos:

| Archivo | Descripción |
|---|---|
| `programa_valido.txt` | Programa válido que demuestra la generación de código intermedio TAC. |
| `error_sintactico.txt` | Prueba de detección de errores sintácticos. |
| `error_gramatical.txt` | Prueba de una estructura que incumple las reglas de la gramática. |
| `error_semantico.txt` | Prueba de incompatibilidad de tipos en operaciones aritméticas. |
| `error_etiqueta.txt` | Prueba de detección de saltos hacia etiquetas inexistentes. |
| `prueba_aritmetica_error.txt` | Prueba de validación de tipos en operaciones aritméticas. |
| `prueba_bitwise.txt` | Prueba de operaciones bit a bit: AND, OR y XOR. |
| `prueba_valida.txt` | Programa adicional para comprobar la compilación y generación de TAC. |
