#include "tabla.h"

/* Arreglos internos de la tabla y sus contadores */
static EntradaSimbolo tabla_simbolos[MAX_SIMBOLOS];
static int num_simbolos = 0;

static EntradaEtiqueta tabla_etiquetas[MAX_ETIQUETAS];
static int num_etiquetas = 0;

/**
 * Reinicia los contadores de las tablas de símbolos y de etiquetas a cero.
 * Debe invocarse antes de iniciar el análisis sintáctico (yyparse).
 */
void inicializar_tablas(void) {
    num_simbolos = 0;
    num_etiquetas = 0;
}

/**
 * Busca una variable global por su identificador en la tabla de símbolos.
 * @param nombre Lexema del identificador a consultar.
 * @return Puntero a la entrada encontrada, o NULL si la variable no ha sido declarada.
 */
EntradaSimbolo* buscar_variable(const char *nombre) {
    for(int i = 0; i < num_simbolos; i++) {
        if(strcmp(tabla_simbolos[i].nombre, nombre) == 0) {
            return &tabla_simbolos[i];
        }
    }
    return NULL;
}

/**
 * Registra una nueva variable global (pulso o reserva) en la tabla de símbolos.
 * Reporta error semántico si el identificador ya fue declarado previamente o si la tabla está llena.
 * @param nombre Lexema de la variable.
 * @param tipo   Tipo de dato de 8 bits (TIPO_PULSO o TIPO_RESERVA).
 * @param linea  Número de línea donde aparece la declaración en el código fuente.
 * @return true si se registró correctamente, false si ocurrió un error.
 */
bool insertar_variable(const char *nombre, TipoDato tipo, int linea) {
    EntradaSimbolo *var_res = buscar_variable(nombre);
    if(var_res != NULL) {
        fprintf(stderr, "Error semántico (línea %d): la variable '%s' ya fue declarada en la línea %d.\n",
                linea, nombre, var_res->linea);
        errores_semanticos++;
        return false;
    }

    if(num_simbolos >= MAX_SIMBOLOS) {
        fprintf(stderr, "Error fatal: tabla de símbolos llena (máximo %d).\n", MAX_SIMBOLOS);
        return false;
    }

    strncpy(tabla_simbolos[num_simbolos].nombre, nombre, MAX_LEXEMA - 1);
    tabla_simbolos[num_simbolos].nombre[MAX_LEXEMA - 1] = '\0';
    tabla_simbolos[num_simbolos].tipo = tipo;
    tabla_simbolos[num_simbolos].linea = linea;
    num_simbolos++;
    return true;
}

/* Registra una nueva etiqueta (ancla) en la tabla de etiquetas.
 * Reporta un error semántico si la etiqueta ya fue declarada previamente o la tabla de etiquetas está llena.
 */
void registrar_ancla(const char *nombre, int linea) {
    for (int i = 0; i < num_etiquetas; i++) {
        if (strcmp(tabla_etiquetas[i].nombre, nombre) == 0) {
            if (tabla_etiquetas[i].definida) {
                fprintf(stderr, "Error semántico (línea %d): la etiqueta '%s' ya fue declarada en la línea %d.\n",
                        linea, nombre, tabla_etiquetas[i].linea);
                errores_semanticos++;
            } else {
                // Venía de un 'saltar' previo: ahora queda oficialmente definida
                tabla_etiquetas[i].definida = true;
                tabla_etiquetas[i].linea = linea;
            }
            return;
        }
    }

    if (num_etiquetas >= MAX_ETIQUETAS) {
        fprintf(stderr, "Error fatal: tabla de etiquetas llena (máximo %d).\n", MAX_ETIQUETAS);
        return;
    }

    strncpy(tabla_etiquetas[num_etiquetas].nombre, nombre, MAX_LEXEMA - 1);
    tabla_etiquetas[num_etiquetas].nombre[MAX_LEXEMA - 1] = '\0';
    tabla_etiquetas[num_etiquetas].definida = true;
    tabla_etiquetas[num_etiquetas].linea = linea;
    num_etiquetas++;
}

/* Registra una nueva etiqueta (salto) en la tabla de etiquetas.
 * Reporta un error semántico si la tabla de etiquetas está llena.
 */
void registrar_salto(const char *nombre, int linea) {
    // Si la etiqueta ya está en la tabla, no hacer nada
    for (int i = 0; i < num_etiquetas; i++) {
        if (strcmp(tabla_etiquetas[i].nombre, nombre) == 0) {
            return;
        }
    }

    // Si no existe, es un salto hacia adelante: registrarla como pendiente
    if (num_etiquetas >= MAX_ETIQUETAS) {
        fprintf(stderr, "Error fatal: tabla de etiquetas llena (máximo %d).\n", MAX_ETIQUETAS);
        return;
    }

    strncpy(tabla_etiquetas[num_etiquetas].nombre, nombre, MAX_LEXEMA - 1);
    tabla_etiquetas[num_etiquetas].nombre[MAX_LEXEMA - 1] = '\0';
    tabla_etiquetas[num_etiquetas].definida = false;
    tabla_etiquetas[num_etiquetas].linea = linea;
    num_etiquetas++;
}

/*
 * Verifica que todas las etiquetas (saltar) no queden si apuntar a una etiqueta (ancla).
 * Reporta un error semántico en caso de que exista una etiqueta (saltar) sin apuntar a nada.
 */
void validar_anclas_pendientes(void) {
    for (int i = 0; i < num_etiquetas; i++) {
        if (!tabla_etiquetas[i].definida) {
            fprintf(stderr, "Error semántico (línea %d): salto a ancla inexistente '%s'.\n",
                    tabla_etiquetas[i].linea, tabla_etiquetas[i].nombre);
            errores_semanticos++;
        }
    }
}
