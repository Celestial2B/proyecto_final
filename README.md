# Compilador de Calculadora de Programador de 8 Bits (TAC)

Proyecto de diseño e implementación de un compilador para una calculadora de programador de 8 bits con arquitectura **Flex → Bison → Análisis Semántico → Código de Tres Direcciones (TAC) Tipado**, ambientado en la terminología alomántica de *Nacidos de la Bruma (Mistborn)*.

---

### Diccionario de Sintaxis

| Elemento | Sintaxis / Símbolo | Equivalente | Ejemplo |
| :--- | :--- | :--- | :--- |
| Entero con signo (`signed`) | `pulso` | `int8_t` | `pulso empuje <- -10;` |
| Entero sin signo (`unsigned`) | `reserva` | `uint8_t` | `reserva viales <- 0x0F;` |
| Asignación | `<-` | `=` | `viales <- viales + 5;` |
| Operaciones aritméticas | `+`, `-` | Suma, Resta | `empuje <- empuje - 2;` |
| AND bit a bit | `alear` | `&` | `viales <- empuje alear 0x0F;` |
| OR bit a bit | `mezclar` | `\|` | `viales <- empuje mezclar viales;` |
| XOR bit a bit | `desviar` | `^` | `viales <- viales desviar 0xFF;` |
| Definición de etiqueta | `ancla <ID>:` | `LABEL:` | `ancla CICLO:` |
| Salto incondicional | `saltar <ID>;` | `goto LABEL;` | `saltar CICLO;` |
| Salto condicional | `si (<cond>) saltar <ID>;` | `if (<cond>) goto LABEL;` | `si (viales > 0) saltar CICLO;` |
| Comentarios | `//` | Comentario de línea | `// Reserva de peltre` |
| Fin de sentencia | `;` | `;` | `reserva total;` |


