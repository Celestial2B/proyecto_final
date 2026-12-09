%option noywrap yylineo

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "compilador.h"

int errores_lexicos = 0;
%}

DIGITO      [0-9]
HEX         [0-9a-fA-F]
LETRA       [a-zA-Z_]
ALFANUM     [a-zA-Z0-9_]

%%
  
// Comentarios y saltos de linea
[ \t\r\n]+    { /* Ignorar espacios, tabulaciones y saltos de línea */ }



%%

