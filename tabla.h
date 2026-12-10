#ifndef TABLA_H
#define TABLA_H

#include "compilador.h"

#define MAX_SIMBOLOS  256
#define MAX_ETIQUETAS 256

/* Estructuras de datos */
typedef struct {
    char nombre[MAX_LEXEMA];
    TipoDato tipo;        // TIPO_PULSO o TIPO_RESERVA
    int linea;            // Línea de declaración
} EntradaSimbolo;

typedef struct {
    char nombre[MAX_LEXEMA];
    bool definida;        // false si 'saltar' aparece antes que 'ancla'
    int linea;
} EntradaEtiqueta;

// Gestión de variables globales
void inicializar_tablas(void);
bool insertar_variable(const char *nombre, TipoDato tipo, int linea);
EntradaSimbolo* buscar_variable(const char *nombre);
void imprimir_tabla_simbolos(void);

// Gestión de etiquetas de salto (ancla / saltar)
void registrar_ancla(const char *nombre, int linea);
void registrar_salto(const char *nombre, int linea);
void validar_anclas_pendientes(void);

#endif /* TABLA_H */