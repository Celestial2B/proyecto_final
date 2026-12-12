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
/*
 * Reglas para AND, OR y XOR.
 *
 * pulso op pulso       -> pulso
 * pulso op reserva     -> reserva
 * reserva op pulso     -> reserva
 * reserva op reserva   -> reserva
 *
 * Convención para literales neutros:
 * - Si se combinan con pulso, adoptan el tipo pulso.
 * - Si se combinan con reserva, el resultado es reserva.
 * - Si ambos son neutros, se considera reserva por defecto.
 */
TipoDato verificar_bitwise(TipoDato izquierdo, TipoDato derecho) {

    // Si algún operando tiene un error previo, se propaga.
    if (izquierdo == TIPO_ERROR || derecho == TIPO_ERROR) {
        return TIPO_ERROR;
    }

    // Si al menos uno es reserva, el resultado es reserva.
    if (izquierdo == TIPO_RESERVA || derecho == TIPO_RESERVA) {
        return TIPO_RESERVA;
    }

    // Ambos operandos son pulso.
    if (izquierdo == TIPO_PULSO && derecho == TIPO_PULSO) {
        return TIPO_PULSO;
    }

    // Un pulso combinado con un literal neutro conserva pulso.
    if (
        (izquierdo == TIPO_PULSO && derecho == TIPO_NEUTRO) ||
        (izquierdo == TIPO_NEUTRO && derecho == TIPO_PULSO)
    ) {
        return TIPO_PULSO;
    }

    // Dos literales neutros se consideran reserva por defecto.
    if (izquierdo == TIPO_NEUTRO && derecho == TIPO_NEUTRO) {
        return TIPO_RESERVA;
    }

    return TIPO_ERROR;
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
TipoDato verificar_unario(
    TipoDato operando,
    bool es_literal,
    long long valor
) {

    if (operando == TIPO_ERROR) {
        return TIPO_ERROR;
    }

    // Un operando signed admite menos unario.
    if (operando == TIPO_PULSO) {
        return TIPO_PULSO;
    }

    // Los literales neutros (0 a 127) pueden
    // convertirse en signed al aplicar el signo menos.
    if (operando == TIPO_NEUTRO) {
        return TIPO_PULSO;
    }

    // Excepción: el literal 128 permite formar -128.
    if (es_literal && valor == 128) {
        return TIPO_PULSO;
    }

    // Los operandos unsigned restantes no se permiten.
    return TIPO_ERROR;
}

bool verificar_rango_literal(long long valor) {

    return valor >= 0 && valor <= 255;
}
