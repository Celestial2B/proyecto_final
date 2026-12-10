#ifndef TAC_H
#define TAC_H

#include "compilador.h"

/*
 * Genera:
 * t1
 * t2
 * t3
 */
char* nuevoTemporal(void);

/*
 * Inicializa un temporal tipado
 */
void generarTemporal(
    ExprAttr *resultado,
    TipoDato tipo
);

/*
 * Emite un cuadruplo
 */
void emitirCuadruplo(
    const char *op,
    const char *arg1,
    const char *arg2,
    const char *resultado
);

#endif
