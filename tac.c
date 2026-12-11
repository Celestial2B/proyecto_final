#include <stdio.h>
#include <string.h>
#include "tac.h"

static InstruccionTAC lista_tac[MAX_CUAD];
static int total_cuadruplas = 0;
static int contador_temporales = 0;

/*
 * Reinicia contadores de
 * instrucciones y temporales
 */
void inicializarTAC(void) {
    total_cuadruplas = 0;
    contador_temporales = 0;
}

/*
 * Genera:
 * t1
 * t2
 * t3
 */
char* nuevoTemporal(void){
    static char temporal[MAX_LEXEMA];
    snprintf(temporal, MAX_LEXEMA, "t%d", ++contador_temporales);
    return temporal;
}

/*
 * Construye un ExprAttr
 * asociado a un temporal tipado
 */
void generarTemporal(ExprAttr *resultado, TipoDato tipo){
    strncpy(resultado->dir, nuevoTemporal(), MAX_LEXEMA - 1);
    resultado->dir[MAX_LEXEMA - 1] = '\0';
    resultado->tipo = tipo;
    resultado->es_literal = false;
    resultado->valor = 0;
}

/*
 * Emita la tasnformación de
 * de TAC a cuadruplos
 */
void emitirCuadruplo(const char *op,const char *arg1, const char *arg2,const char *resultado)
{
    if (total_cuadruplas >= MAX_CUAD) {
        fprintf(stderr, "Error fatal: límite de cuádruplas excedido (%d).\n", MAX_CUAD);
        return;
    }

    strncpy(lista_tac[total_cuadruplas].op, op ? op : "-", MAX_LEXEMA - 1);
    strncpy(lista_tac[total_cuadruplas].arg1, arg1 ? arg1 : "-", MAX_LEXEMA - 1);
    strncpy(lista_tac[total_cuadruplas].arg2, (arg2 && arg2[0] != '\0') ? arg2 : "-", MAX_LEXEMA - 1);
    strncpy(lista_tac[total_cuadruplas].resultado, resultado ? resultado : "-", MAX_LEXEMA - 1);

    total_cuadruplas++;
}

/*
 * Imprime TAC en formato
 * de cuadruplos
 */
void imprimirTAC(void){
    printf("\n=== CODIGO INTERMEDIO (TAC) ===\n");
    for (int i = 0; i < total_cuadruplas; i++) {
        printf("%d: (%s, %s, %s, %s)\n",
               i,
               lista_tac[i].op,
               lista_tac[i].arg1,
               lista_tac[i].arg2,
               lista_tac[i].resultado);
    }
}
