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
| :--- | :--- |
| `scanner.l` | Analizador léxico (Flex) |
| `semantica.h` / `semantica.c` | Reglas semánticas |
| `tabla_simbolos.h` / `tabla_simbolos.c` | Gestión de variables |
| `etiquetas.h` / `etiquetas.c` | Gestión de etiquetas y gotos |
| `tac.h` / `tac.c` | Generación de TAC y temporales tipados |
