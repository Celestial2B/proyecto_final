#include <stdio.h>
#include <string.h>

#include "etiquetas.h"

static Etiqueta etiquetas[MAX_ETIQUETAS];
static int total_etiquetas = 0;

void inicializarEtiquetas(void)
{
    total_etiquetas = 0;
}

static int buscarIndice(
    const char* nombre
)
{
    for(int i = 0; i < total_etiquetas; i++)
    {
        if(strcmp(etiquetas[i].nombre, nombre) == 0)
        {
            return i;
        }
    }

    return -1;
}

void registrarGoto(
    const char* nombre
)
{
    if(buscarIndice(nombre) != -1)
    {
        return;
    }

    strcpy(
        etiquetas[total_etiquetas].nombre,
        nombre
    );

    etiquetas[total_etiquetas].definida = false;

    total_etiquetas++;
}

bool definirEtiqueta(
    const char* nombre
)
{
    int indice = buscarIndice(nombre);

    if(indice == -1)
    {
        strcpy(
            etiquetas[total_etiquetas].nombre,
            nombre
        );

        etiquetas[total_etiquetas].definida = true;

        total_etiquetas++;

        return true;
    }

    if(etiquetas[indice].definida)
    {
        return false;
    }

    etiquetas[indice].definida = true;

    return true;
}

bool verificarEtiquetasPendientes(void)
{
    bool correcto = true;

    for(int i = 0; i < total_etiquetas; i++)
    {
        if(!etiquetas[i].definida)
        {
            printf(
                "Error: etiqueta '%s' no definida\n",
                etiquetas[i].nombre
            );

            correcto = false;
        }
    }

    return correcto;
}
