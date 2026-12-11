%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "compilador.h"
#include "parser.tab.h"
#include <errno.h>
#include <limits.h>

int errores_lexicos = 0;
%}

%option noyywrap
%option yylineno

DIGITO      [0-9]
HEX         [0-9a-fA-F]
LETRA       [a-zA-Z_]
ALFANUM     [a-zA-Z0-9_]

static long long convertir_literal(const char *texto, int base) {

    char *fin = NULL;

    errno = 0;

    long long valor = strtoll(texto, &fin, base);

    // Si el número excede la capacidad de long long,
    // devolvemos un valor que el análisis semántico
    // identificará como fuera de rango de 8 bits.
    if (errno == ERANGE || fin == texto || *fin != '\0') {
        return LLONG_MAX;
    }

    return valor;
}

%%
  
    /* Comentarios y saltos de línea */
[ \t\r\n]+                   { /* Ignorar espacios, tabulaciones y saltos de línea */ }
"//".*                       { /* Ignora comentarios de una sola línea */ }
"/*"([^*]|\*+[^*/])*\*+"/"   { /* Ignora comentarios de varias líneas */ }

    /* Palabras reservadas (Se colocan antes del identificador) */
"pulso"             { return TOK_PULSO; }
"reserva"           { return TOK_RESERVA; }
"ancla"             { return TOK_ANCLA; }
"saltar"            { return TOK_SALTAR; }
"si"                { return TOK_SI; }

    /* Operaciones booleanas bit a bit */
"alear"             { return TOK_ALEAR; }
"mezclar"           { return TOK_MEZCLAR; }
"desviar"           { return TOK_DESVIAR; }

    /* Asignación y operaciones aritméticas */
"="                 { return TOK_ASIG; }
"+"                 { return TOK_SUMA; }
"-"                 { return TOK_RESTA; }

    /* Operadores relacionales */
"=="                { return TOK_EQ; }
"!="                { return TOK_NEQ; }
"<="                { return TOK_MENOR_IG; }
">="                { return TOK_MAYOR_IG; }
"<"                 { return TOK_MENOR; }
">"                 { return TOK_MAYOR; }

    /* Delimitadores */
";"                 { return TOK_PYC; }
":"                 { return TOK_DOSPUNTOS; }
"("                 { return TOK_PAR_IZQ; }
")"                 { return TOK_PAR_DER; }

    /* Literales hexadecimales */
0[xX]{HEX}+         { 
                        yylval.num = (int)strtol(yytext, NULL, 16);
                        return TOK_NUM;
                    }

0[xX]{ALFANUM}*     {
                        fprintf(stderr, "Error léxico (línea %d): hexadecimal mal formado '%s'\n", yylineno, yytext);
                        errores_lexicos++;
                    }

    /* Literales decimales */
{DIGITO}+           {
                        yylval.num = (int)strtol(yytext, NULL, 10);
                        return TOK_NUM;
                    }

    /* Identificadores */
{LETRA}{ALFANUM}*   {
                        strncpy(yylval.str, yytext, MAX_LEXEMA - 1);
                        yylval.str[MAX_LEXEMA - 1] = '\0';
                        return TOK_ID;
                    }

    /* Recuperación de errores léxicos (caracteres inválidos) */
.                   {
                        fprintf(stderr, "Error léxico (línea %d): carácter no permitido '%s'\n", yylineno, yytext);
                        errores_lexicos++;
                    }

%%

