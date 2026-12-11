#ifndef TAC_H
#define TAC_H

#include "compilador.h"

#define MAX_TAC 1024

typedef struct {
    char op[MAX_LEXEMA];
    char arg1[MAX_LEXEMA];
    char arg2[MAX_LEXEMA];
    char resultado[MAX_LEXEMA];
} InstruccionTAC;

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

/*
 * Reinicia contadores de
 * instrucciones y temporales
 */
void inicializarTAC(void);

/*
 * Imprime TAC en formato
 * de cuadruplos
 */
void imprimirTAC(void);

#endif
