%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "compilador.h"
#include "parser.tab.h"  /* Generado automáticamente por Bison */

int errores_lexicos = 0;
%}

/* Opciones de Flex: rastrear número de línea automáticamente y sin yywrap */
%option noyywrap
%option yylineno

/* Definiciones regulares auxiliares */
DIGITO      [0-9]
HEX_DIG     [0-9a-fA-F]
LETRA       [a-zA-Z_]
ALFANUM     [a-zA-Z0-9_]

%%

/* 1. Espacios en blanco y comentarios de línea (se descartan) */
[ \t\r\n]+              { /* Ignorar espacios y saltos de línea */ }
"//".*                  { /* Ignorar comentarios de línea */ }

/* 2. Palabras reservadas (DEBEN ir antes de TOK_ID) */
"pulso"                 { return TOK_TIPO_SIGNED; }
"reserva"               { return TOK_TIPO_UNSIGNED; }
"alear"                 { return TOK_AND; }
"mezclar"               { return TOK_OR; }
"desviar"               { return TOK_XOR; }
"ancla"                 { return TOK_ANCLA; }
"saltar"                { return TOK_SALTAR; }
"si"                    { return TOK_SI; }

/* 3. Operadores compuestos (DEBEN ir antes de operadores simples) */
"<-"                    { return TOK_ASIG; }
"=="                    { return TOK_EQ; }
"!="                    { return TOK_NE; }
"<="                    { return TOK_LE; }
">="                    { return TOK_GE; }

/* 4. Operadores simples y delimitadores */
"<"                     { return TOK_LT; }
">"                     { return TOK_GT; }
"+"                     { return TOK_SUMA; }
"-"                     { return TOK_RESTA; }
";"                     { return TOK_PUNTO_COMA; }
":"                     { return TOK_DOS_PUNTOS; }
"("                     { return TOK_PAR_IZQ; }
")"                     { return TOK_PAR_DER; }

/* 5. Literales hexadecimales válidos y captura de hexadecimales mal formados */
0[xX]{HEX_DIG}+         {
                            yylval.num = strtol(yytext, NULL, 16);
                            return TOK_NUM_HEX;
                        }
0[xX]{ALFANUM}*         {
                            fprintf(stderr, "Error lexico (linea %d): literal hexadecimal mal formado '%s'\n",
                                    yylineno, yytext);
                            errores_lexicos++;
                        }

/* 6. Literales decimales no negativos (el signo '-' se procesa en Bison) */
{DIGITO}+               {
                            yylval.num = strtol(yytext, NULL, 10);
                            return TOK_NUM_DEC;
                        }

/* 7. Identificadores */
{LETRA}{ALFANUM}*       {
                            yylval.str = strdup(yytext);
                            return TOK_ID;
                        }

/* 8. Regla comodín para recuperación de errores léxicos */
.                       {
                            fprintf(stderr, "Error lexico (linea %d): caracter no reconocido '%s'\n",
                                    yylineno, yytext);
                            errores_lexicos++;
                        }

%%