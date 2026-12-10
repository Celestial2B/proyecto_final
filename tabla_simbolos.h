#ifndef TABLA_SIMBOLOS_H
#define TABLA_SIMBOLOS_H

#include "compilador.h"

#define MAX_SIMBOLOS 256

typedef struct
{
    char nombre[MAX_LEXEMA];
    TipoDato tipo;
    int linea;
}
Simbolo;

/*
 * Inicializa la tabla
 */
void inicializarTablaSimbolos(void);

/*
 * Inserta una variable
 */
bool insertarSimbolo(
    const char* nombre,
    TipoDato tipo,
    int linea
);

/*
 * Busca una variable
 */
Simbolo* buscarSimbolo(
    const char* nombre
);

/*
 * Verifica si existe
 */
bool existeSimbolo(
    const char* nombre
);

/*
 * Imprime la tabla
 */
void imprimirTablaSimbolos(void);

#endif
