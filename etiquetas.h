#ifndef ETIQUETAS_H
#define ETIQUETAS_H

#include <stbool.h>
#include "compilador.h"

#define MAX_ETIQUETAS 256
#define MAX_NOMBRE_ETIQUETA 64

typedef struct
{
    char nombre[MAX_NOMBRE_ETIQUETA];
    bool definida;
}
Etiqueta;

void inicializarEtiquetas(void);

void registrarGoto(
    const char* nombre
);

bool definirEtiqueta(
    const char* nombre
);

bool verificarEtiquetasPendientes(void);

#endif
