#include <stdio.h>
#include <string.h>

#include "tabla_simbolos.h"

static Simbolo tabla[MAX_SIMBOLOS];
static int total_simbolos = 0;

void inicializarTablaSimbolos(void)
{
    total_simbolos = 0;
}

bool existeSimbolo(
    const char* nombre
)
{
    for(int i = 0; i < total_simbolos; i++)
    {
        if(strcmp(tabla[i].nombre, nombre) == 0)
        {
            return true;
        }
    }

    return false;
}

Simbolo* buscarSimbolo(
    const char* nombre
)
{
    for(int i = 0; i < total_simbolos; i++)
    {
        if(strcmp(tabla[i].nombre, nombre) == 0)
        {
            return &tabla[i];
        }
    }

    return NULL;
}

bool insertarSimbolo(
    const char* nombre,
    TipoDato tipo,
    int linea
)
{
    if(existeSimbolo(nombre))
    {
        return false;
    }

    if(total_simbolos >= MAX_SIMBOLOS)
    {
        return false;
    }

    strcpy(
        tabla[total_simbolos].nombre,
        nombre
    );

    tabla[total_simbolos].tipo = tipo;
    tabla[total_simbolos].linea = linea;

    total_simbolos++;

    return true;
}

void imprimirTablaSimbolos(void)
{
    printf("\n=== TABLA DE SIMBOLOS ===\n");

    for(int i = 0; i < total_simbolos; i++)
    {
        printf(
            "%s | tipo=%d | linea=%d\n",
            tabla[i].nombre,
            tabla[i].tipo,
            tabla[i].linea
        );
    }

    printf("=========================\n");
}
