#ifndef COMPILADOR_H
#define COMPILADOR_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>

#define MAX_LEXEMA 64
#define MAX_SIMBOLOS  256
#define MAX_ETIQUETAS 256
#define MAX_CUAD      1024

// 1. Tipos de datos de lenguaje
typedef enum {
    TIPO_ERROR = -1,
    TIPO_NEUTRO = 0,  // Literales 0..127
    TIPO_PULSO,       // signed   (-128 a 127)
    TIPO_RESERVA      // unsigned (0 a 255)
} TipoDato;

// 2. Códigos de operadores y control
typedef enum {
    OP_ASIG,          // =
    OP_SUMA,          // +
    OP_RESTA,         // -
    OP_ALEAR,         // alear   (&) 
    OP_MEZCLAR,       // mezclar (|)
    OP_DESVIAR,       // desviar (^) 
    OP_EQ,            // == 
    OP_NEQ,           // != 
    OP_LT,            // < 
    OP_LE,            // <= 
    OP_GT,            // > 
    OP_GE,            // >= 
    OP_LABEL,         // ancla <ID>: 
    OP_GOTO,          // saltar <ID>; 
    OP_IF_GOTO        // si (<cond>) saltar <ID>; 
} CodigoOp;

// 3. Atributo que pasa entre Bison, Semántica y Cuádrupla
typedef struct {
    char dir[MAX_LEXEMA]; // Nombre de variable, literal o temporal
    TipoDato tipo;
    bool es_literal;
    int valor;
} ExprAttr;

// 4. Variables globales compartidas
extern int yylineno;
extern int errores_lexicos;
extern int errores_sintacticos;
extern int errores_semanticos;

// 5. Estructuras de las tablas
typedef struct {
    char nombre[MAX_LEXEMA];
    TipoDato tipo;        // TIPO_PULSO o TIPO_RESERVAA
    int linea;            // Línea de declaración
} EntradaSimbolo;

typedef struct {
    char nombre[MAX_LEXEMA];
    bool definida;        
    int linea;
} EntradaEtiqueta;

// 6. Funciones de las tablas
void inicializar_tablas(void);
bool insertar_variable(const char *nombre, TipoDato tipo, int linea);
EntradaSimbolo* buscar_variable(const char *nombre);
void registrar_ancla(const char *nombre, int linea);
void registrar_salto(const char *nombre, int linea);
void validar_anclas_pendientes(void);

#endif