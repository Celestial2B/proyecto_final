#include <stdio.h>
#include <string.h>

#include "tac.h"

static int contador_temporales = 0;

/*
 * Genera:
 * t1
 * t2
 * t3
 */
char* nuevoTemporal(void)
{
    static char temporal[32];

    sprintf(
        temporal,
        "t%d",
        ++contador_temporales
    );

    return temporal;
}

/*
 * Construye un ExprAttr
 * asociado a un temporal tipado
 */
void generarTemporal(
    ExprAttr *resultado,
    TipoDato tipo
)
{
    strcpy(
        resultado->dir,
        nuevoTemporal()
    );

    resultado->tipo = tipo;
    resultado->es_literal = false;
    resultado->valor = 0;
}

/*
 * Imprime TAC en formato
 * de cuadruplos
 */
void emitirCuadruplo(
    const char *op,
    const char *arg1,
    const char *arg2,
    const char *resultado
)
{
    printf(
        "(%s, %s, %s, %s)\n",
        op,
        arg1,
        arg2,
        resultado
    );
}
