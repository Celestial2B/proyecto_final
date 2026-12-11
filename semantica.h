#ifndef SEMANTICA_H
#define SEMANTICA_H

#include "compilador.h"

/*
 * Operaciones aritméticas (+,-)
 */

bool verificar_rango_literal(long long valor);

TipoDato verificar_aritmetica(
    TipoDato izquierdo,
    TipoDato derecho
);

/*
 * Operaciones bit a bit
 * alear, mezclar, desviar
 */
TipoDato verificar_bitwise(
    TipoDato izquierdo,
    TipoDato derecho
);

/*
 * Asignaciones
 */
bool verificar_asignacion(
    TipoDato destino,
    TipoDato expresion
);

/*
 * Comparaciones relacionales
 */
bool verificar_relacional(
    TipoDato izquierdo,
    TipoDato derecho
);

/*
 * Reporte de errores semánticos
 */
void error_semantico(
    const char *mensaje
);

/*
 * Menos unario (-expr)
 */
TipoDato verificar_unario(
    TipoDato operando,
    bool es_literal,
    long long valor);

#endif
