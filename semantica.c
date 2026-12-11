#include "semantica.h"

int errores_semanticos = 0;

/*
 * Reportar error semántico
 */
void error_semantico(const char *mensaje) {
    fprintf(stderr, "Error semántico (línea %d): %s\n", yylineno, mensaje);
    errores_semanticos++;
}

/*
 * Reglas para + y -
 *
 * pulso + pulso -> pulso
 * reserva + reserva -> reserva
 * mezcla -> ERROR
 */
TipoDato verificar_aritmetica(TipoDato izquierdo, TipoDato derecho) {
    if(izquierdo == TIPO_ERROR && derecho ==TIPO_ERROR) {
        return TIPO_ERROR;
    }

    if(izquierdo == TIPO_NEUTRO) {
        return derecho;
    }

    if(derecho == TIPO_NEUTRO) {
        return izquierdo;
    }

    if(izquierdo == derecho) {
        return izquierdo;
    }

    return TIPO_ERROR;
}

/*
 * Reglas para alear / mezclar / desviar
 *
 * pulso op pulso -> pulso
 * si aparece reserva -> reserva
 */
TipoDato verificar_bitwise(TipoDato izquierdo, TipoDato derecho) {
    if(izquierdo == TIPO_ERROR && derecho ==TIPO_ERROR) {
        return TIPO_ERROR;
    }

    if(izquierdo == TIPO_RESERVA && derecho == TIPO_RESERVA) {
        return TIPO_RESERVA;
    }

    if(izquierdo == TIPO_PULSO && derecho == TIPO_RESERVA) {
        return TIPO_PULSO;
    }

    return TIPO_NEUTRO;
}

/*
 * Reglas de asignación
 *
 * pulso <- pulso OK
 * reserva <- reserva OK
 * pulso <- reserva OK
 * reserva <- pulso ERROR
 */
bool verificar_asignacion(TipoDato destino, TipoDato expresion) {
    if(destino == TIPO_ERROR || expresion == TIPO_ERROR) {
        return false;
    }

    if (destino == TIPO_RESERVA && expresion == TIPO_PULSO) {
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
bool verificar_relacional(TipoDato izquierdo,TipoDato derecho){
    if (izquierdo == TIPO_ERROR || derecho == TIPO_ERROR) {
        return false;
    }

    if (izquierdo == TIPO_NEUTRO || derecho == TIPO_NEUTRO) {
        return true;
    }

    return izquierdo == derecho;
}

/*
 * Menos unario (-expr)
 *
 * pulso -> pulso OK
 * neutro -> pulso OK
 * reserva -> ERROR
 */
TipoDato verificar_unario(TipoDato operando) {
    if(operando == TIPO_ERROR){
        return TIPO_ERROR;
    }

    if(operando == TIPO_RESERVA){
        return TIPO_ERROR;
    }

    return TIPO_PULSO;
}
