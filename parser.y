%{
#include "compilador.h"
#include "tabla.h"
#include "semantica.h"
#include "tac.h"

int yylex(void);
void yyerror(const char *s);
extern char *yytext;

int errores_sintacticos = 0;
%}

%union {
    long long num;
    char str[MAX_LEXEMA];
    TipoDato tipo;
    CodigoOp op;
    ExprAttr expr;
}

%token TOK_PULSO TOK_RESERVA TOK_ANCLA TOK_SALTAR TOK_SI
%token TOK_ALEAR TOK_MEZCLAR TOK_DESVIAR
%token TOK_ASIG TOK_SUMA TOK_RESTA
%token TOK_EQ TOK_NEQ TOK_MENOR_IG TOK_MAYOR_IG TOK_MENOR TOK_MAYOR
%token TOK_PYC TOK_DOSPUNTOS TOK_PAR_IZQ TOK_PAR_DER
%token <num> TOK_NUM
%token <str> TOK_ID

%type <tipo> tipo_dato
%type <op> op_relacional
%type <expr> expr condicion

%left TOK_MEZCLAR
%left TOK_DESVIAR
%left TOK_ALEAR
%left TOK_SUMA TOK_RESTA
%right UMINUS

%start programa

%%

programa
    : lista_declaraciones lista_sentencias
      {
          validar_anclas_pendientes();
      }
    ;
  
/* Bloque de declaraciones globales */
lista_declaraciones
    :
    | lista_declaraciones declaracion
    ;

declaracion
    : tipo_dato TOK_ID TOK_PYC
      {
          insertar_variable($2, $1, yylineno);
      }
    | tipo_dato TOK_ID TOK_ASIG expr TOK_PYC
      {
          if (insertar_variable($2, $1, yylineno)) {
              if (verificar_asignacion($1, $4.tipo)) {
                  emitirCuadruplo("=", $4.dir, "-", $2);
              } else if ($4.tipo != TIPO_ERROR) {
                  error_semantico("Tipos incompatibles en inicialización");
              }
          }
      }
    ;

tipo_dato
    : TOK_PULSO    { $$ = TIPO_PULSO; }
    | TOK_RESERVA  { $$ = TIPO_RESERVA; }
    ;

/* Bloque de sentencias ejecutables */
lista_sentencias
    : /* vacío */
    | lista_sentencias sentencia
    ;

sentencia
    : TOK_ID TOK_ASIG expr TOK_PYC
      {
          EntradaSimbolo *sim = buscar_variable($1);
          if (sim == NULL) {
              error_semantico("Variable no declarada en asignación");
          } else if (verificar_asignacion(sim->tipo, $3.tipo)) {
              emitirCuadruplo("=", $3.dir, "-", $1);
          } else if ($3.tipo != TIPO_ERROR) {
              error_semantico("Tipos incompatibles en asignación");
          }
      }
    | TOK_ANCLA TOK_ID TOK_DOSPUNTOS
      {
          registrar_ancla($2, yylineno);
          emitirCuadruplo("LABEL", "-", "-", $2);
      }
    | TOK_SALTAR TOK_ID TOK_PYC
      {
          registrar_salto($2, yylineno);
          emitirCuadruplo("GOTO", "-", "-", $2);
      }
    | TOK_SI TOK_PAR_IZQ condicion TOK_PAR_DER TOK_SALTAR TOK_ID TOK_PYC
      {
          registrar_salto($6, yylineno);
          emitirCuadruplo("IF_TRUE", $3.dir, "-", $6);
      }
    | error TOK_PYC
      {
          yyerrok; /* Recuperación ante error sintáctico hasta el siguiente ';' */
      }
    ;

/* Condiciones relacionales */
condicion
    : expr op_relacional expr
      {
          if ($1.tipo == TIPO_ERROR || $3.tipo == TIPO_ERROR) {
              $$.tipo = TIPO_ERROR;
          } else if (!verificar_relacional($1.tipo, $3.tipo)) {
              error_semantico("Tipos incompatibles en comparación relacional");
              $$.tipo = TIPO_ERROR;
          } else {
              const char *op_txt = "==";
              switch ($2) {
                  case TOK_EQ:       op_txt = "=="; break;
                  case TOK_NEQ:      op_txt = "!="; break;
                  case TOK_MENOR:    op_txt = "<";  break;
                  case TOK_MENOR_IG: op_txt = "<="; break;
                  case TOK_MAYOR:    op_txt = ">";  break;
                  case TOK_MAYOR_IG: op_txt = ">="; break;
                  default: break;
              }
              generarTemporal(&$$, TIPO_NEUTRO);
              emitirCuadruplo(op_txt, $1.dir, $3.dir, $$.dir);
          }
      }
    ;

op_relacional
    : TOK_EQ        { $$ = TOK_EQ; }
    | TOK_NEQ       { $$ = TOK_NEQ; }
    | TOK_MENOR     { $$ = TOK_MENOR; }
    | TOK_MENOR_IG  { $$ = TOK_MENOR_IG; }
    | TOK_MAYOR     { $$ = TOK_MAYOR; }
    | TOK_MAYOR_IG  { $$ = TOK_MAYOR_IG; }
    ;

/* Expresiones aritméticas y bit a bit */
expr
    : expr TOK_SUMA expr
      {
          TipoDato t = verificar_aritmetica($1.tipo, $3.tipo);
          if (t == TIPO_ERROR) {
              if ($1.tipo != TIPO_ERROR && $3.tipo != TIPO_ERROR)
                  error_semantico("Tipos incompatibles en suma '+'");
              $$.tipo = TIPO_ERROR;
          } else {
              generarTemporal(&$$, t);
              emitirCuadruplo("+", $1.dir, $3.dir, $$.dir);
          }
      }
| TOK_RESTA expr %prec UMINUS
{
    TipoDato t = verificar_unario(
        $2.tipo,
        $2.es_literal,
        $2.valor
    );

    if (t == TIPO_ERROR) {

        if ($2.tipo != TIPO_ERROR) {

            if ($2.es_literal && $2.valor > 128) {
                error_semantico(
                    "Literal negativo fuera del rango signed de 8 bits (-128 a -1)"
                );
            } else {
                error_semantico(
                    "No se puede aplicar '-' unario a un operando unsigned"
                );
            }
        }

        $$.tipo = TIPO_ERROR;
        $$.es_literal = false;
        $$.valor = 0;
        strcpy($$.dir, "0");

    } else {

        // Si es un literal, conservamos el valor negativo.
        if ($2.es_literal) {

            snprintf(
                $$.dir,
                MAX_LEXEMA,
                "%lld",
                -$2.valor
            );

            $$.tipo = TIPO_PULSO;
            $$.es_literal = true;
            $$.valor = -$2.valor;

        } else {

            // Si es una variable o una expresión,
            // generamos una operación unaria en TAC.
            generarTemporal(&$$, t);

            emitirCuadruplo(
                "UMINUS",
                $2.dir,
                "-",
                $$.dir
            );
        }
    }
}
    | expr TOK_ALEAR expr
      {
          TipoDato t = verificar_bitwise($1.tipo, $3.tipo);
          if (t == TIPO_ERROR) {
              $$.tipo = TIPO_ERROR;
          } else {
              generarTemporal(&$$, t);
              emitirCuadruplo("alear", $1.dir, $3.dir, $$.dir);
          }
      }
    | expr TOK_DESVIAR expr
      {
          TipoDato t = verificar_bitwise($1.tipo, $3.tipo);
          if (t == TIPO_ERROR) {
              $$.tipo = TIPO_ERROR;
          } else {
              generarTemporal(&$$, t);
              emitirCuadruplo("desviar", $1.dir, $3.dir, $$.dir);
          }
      }
    | expr TOK_MEZCLAR expr
      {
          TipoDato t = verificar_bitwise($1.tipo, $3.tipo);
          if (t == TIPO_ERROR) {
              $$.tipo = TIPO_ERROR;
          } else {
              generarTemporal(&$$, t);
              emitirCuadruplo("mezclar", $1.dir, $3.dir, $$.dir);
          }
      }
    | TOK_RESTA expr %prec UMINUS
      {
          TipoDato t = verificar_unario($2.tipo);
          if (t == TIPO_ERROR) {
              if ($2.tipo != TIPO_ERROR)
                  error_semantico("No se puede aplicar '-' unario a tipo 'reserva'");
              $$.tipo = TIPO_ERROR;
          } else {
              generarTemporal(&$$, t);
              emitirCuadruplo("UMINUS", $2.dir, "-", $$.dir);
          }
      }
    | TOK_PAR_IZQ expr TOK_PAR_DER
      {
          $$ = $2;
      }
    | TOK_ID
      {
          EntradaSimbolo *sim = buscar_variable($1);
          strncpy($$.dir, $1, MAX_LEXEMA - 1);
          $$.dir[MAX_LEXEMA - 1] = '\0';
          $$.es_literal = false;
          $$.valor = 0;

          if (sim == NULL) {
              error_semantico("Variable no declarada en expresión");
              $$.tipo = TIPO_ERROR;
          } else {
              $$.tipo = sim->tipo;
          }
      }
| TOK_NUM
{
    snprintf($$.dir, MAX_LEXEMA, "%lld", $1);

    $$.es_literal = true;
    $$.valor = $1;

    // Primero verificamos el rango permitido.
    if (!verificar_rango_literal($1)) {

        error_semantico(
            "Constante fuera del rango de 8 bits (0 a 255)"
        );

        $$.tipo = TIPO_ERROR;

    } else {

        // 0..127: literal neutro.
        // 128..255: literal unsigned.
        $$.tipo = ($1 <= 127)
                    ? TIPO_NEUTRO
                    : TIPO_RESERVA;
    }
}
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error sintáctico (línea %d): %s cerca de '%s'\n", yylineno, s, yytext);
    errores_sintacticos++;
}

int main(void) {
    inicializar_tablas();
    inicializarTAC();

    yyparse();

    if (errores_lexicos == 0 && errores_sintacticos == 0 && errores_semanticos == 0) {
        imprimirTAC();
        printf("\nCompilación exitosa.\n");
        return 0;
    }

    fprintf(stderr, "\nCompilación fallida (léxicos: %d, sintácticos: %d, semánticos: %d).\n",
            errores_lexicos, errores_sintacticos, errores_semanticos);
    return 1;
}
