#include "semantica.h"

int errores_semanticos = 0;

/*
 * Reportar error semántico
 */
void error_semantico(
    const char *mensaje
)
{
    fprintf(
        stderr,
        "Error semántico (línea %d): %s\n",
        yylineno,
        mensaje
    );

    errores_semanticos++;
}

/*
 * Reglas para + y -
 *
 * pulso + pulso -> pulso
 * reserva + reserva -> reserva
 * mezcla -> ERROR
 */
TipoDato verificar_aritmetica(
    TipoDato izquierdo,
    TipoDato derecho
)
{
    if(
        izquierdo == TIPO_PULSO &&
        derecho == TIPO_PULSO
    )
    {
        return TIPO_PULSO;
    }

    if(
        izquierdo == TIPO_RESERVA &&
        derecho == TIPO_RESERVA
    )
    {
        return TIPO_RESERVA;
    }

    return TIPO_ERROR;
}

/*
 * Reglas para alear / mezclar / desviar
 *
 * pulso op pulso -> pulso
 * si aparece reserva -> reserva
 */
TipoDato verificar_bitwise(
    TipoDato izquierdo,
    TipoDato derecho
)
{
    if(
        izquierdo == TIPO_PULSO &&
        derecho == TIPO_PULSO
    )
    {
        return TIPO_PULSO;
    }

    return TIPO_RESERVA;
}

/*
 * Reglas de asignación
 *
 * pulso <- pulso OK
 * reserva <- reserva OK
 * pulso <- reserva OK
 * reserva <- pulso ERROR
 */
bool verificar_asignacion(
    TipoDato destino,
    TipoDato expresion
)
{
    if(
        destino == TIPO_RESERVA &&
        expresion == TIPO_PULSO
    )
    {
        return false;
    }

    return true;
}

/*
 * Comparaciones relacionales
 *
 * pulso rel pulso OK
 * reserva rel reserva OK
 * mezcla ERROR
 */
bool verificar_relacional(
    TipoDato izquierdo,
    TipoDato derecho
)
{
    return izquierdo == derecho;
}
