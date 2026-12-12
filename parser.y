
%{
#include "compilador.h"
#include "tabla.h"
#include "semantica.h"
#include "tac.h"

int yylex(void);
void yyerror(const char *s);
extern char *yytext;

int errores_sintacticos = 0;

/*
 * Inicializa una expresión que contiene
 * un error semántico.
 */
static void marcar_expr_error(ExprAttr *expr) {

    expr->dir[0] = '\0';
    expr->tipo = TIPO_ERROR;
    expr->es_literal = false;
    expr->valor = 0;
}

%}

/* Atributos semánticos */
%union {
    long long num;
    char str[MAX_LEXEMA];
    TipoDato tipo;
    CodigoOp op;
    ExprAttr expr;
}

/* Tokens */
%token TOK_PULSO TOK_RESERVA TOK_ANCLA TOK_SALTAR TOK_SI

%token TOK_ALEAR TOK_MEZCLAR TOK_DESVIAR

%token TOK_ASIG TOK_SUMA TOK_RESTA

%token TOK_EQ TOK_NEQ
%token TOK_MENOR_IG TOK_MAYOR_IG
%token TOK_MENOR TOK_MAYOR

%token TOK_PYC TOK_DOSPUNTOS
%token TOK_PAR_IZQ TOK_PAR_DER

%token <num> TOK_NUM
%token <str> TOK_ID

/* Tipos de atributos */
%type <tipo> tipo_dato
%type <op> op_relacional
%type <expr> expr condicion

/*
 * Precedencia de operadores:
 *
 * Mayor prioridad:
 * 1. Paréntesis
 * 2. Menos unario
 * 3. Suma y resta
 * 4. AND
 * 5. XOR
 * 6. OR
 *
 * La asignación y las comparaciones
 * se manejan mediante producciones independientes.
 */
%left TOK_MEZCLAR
%left TOK_DESVIAR
%left TOK_ALEAR
%left TOK_SUMA TOK_RESTA
%right UMINUS

%start programa

%%

/* ==========================================
   1. ESTRUCTURA GENERAL DEL PROGRAMA
   ========================================== */

programa
    : lista_declaraciones lista_sentencias
      {
          validar_anclas_pendientes();
      }
    ;

/* ==========================================
   2. DECLARACIONES GLOBALES
   ========================================== */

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

                  emitirCuadruplo(
                      "=",
                      $4.dir,
                      "-",
                      $2
                  );

              } else if ($4.tipo != TIPO_ERROR) {

                  error_semantico(
                      "Tipos incompatibles en inicialización"
                  );
              }
          }
      }
    ;

tipo_dato
    : TOK_PULSO
      {
          $$ = TIPO_PULSO;
      }

    | TOK_RESERVA
      {
          $$ = TIPO_RESERVA;
      }
    ;

/* ==========================================
   3. LISTA DE SENTENCIAS
   ========================================== */

lista_sentencias
    :
    | lista_sentencias sentencia
    ;

sentencia
    : TOK_ID TOK_ASIG expr TOK_PYC
      {
          EntradaSimbolo *sim = buscar_variable($1);

          if (sim == NULL) {

              error_semantico(
                  "Variable no declarada en asignación"
              );

          } else if (verificar_asignacion(sim->tipo, $3.tipo)) {

              emitirCuadruplo(
                  "=",
                  $3.dir,
                  "-",
                  $1
              );

          } else if ($3.tipo != TIPO_ERROR) {

              error_semantico(
                  "Tipos incompatibles en asignación"
              );
          }
      }

    | TOK_ANCLA TOK_ID TOK_DOSPUNTOS
      {
          registrar_ancla($2, yylineno);

          emitirCuadruplo(
              "LABEL",
              "-",
              "-",
              $2
          );
      }

    | TOK_SALTAR TOK_ID TOK_PYC
      {
          registrar_salto($2, yylineno);

          emitirCuadruplo(
              "GOTO",
              "-",
              "-",
              $2
          );
      }

    | TOK_SI TOK_PAR_IZQ condicion TOK_PAR_DER
      TOK_SALTAR TOK_ID TOK_PYC
      {
          if ($3.tipo != TIPO_ERROR) {

              registrar_salto($6, yylineno);

              emitirCuadruplo(
                  "IF_TRUE",
                  $3.dir,
                  "-",
                  $6
              );
          }
      }

    /* Recuperación ante errores sintácticos */
    | error TOK_PYC
      {
          yyerrok;
      }
    ;

/* ==========================================
   4. CONDICIONES RELACIONALES
   ========================================== */

condicion
    : expr op_relacional expr
      {
          if (
              $1.tipo == TIPO_ERROR ||
              $3.tipo == TIPO_ERROR
          ) {

              marcar_expr_error(&$$);

          } else if (!verificar_relacional($1.tipo, $3.tipo)) {

              error_semantico(
                  "Tipos incompatibles en comparación relacional"
              );

              marcar_expr_error(&$$);

          } else {

              const char *op_txt = "==";

              switch ($2) {

    case OP_EQ:
        op_txt = "==";
        break;

    case OP_NEQ:
        op_txt = "!=";
        break;

    case OP_LT:
        op_txt = "<";
        break;

    case OP_LE:
        op_txt = "<=";
        break;

    case OP_GT:
        op_txt = ">";
        break;

    case OP_GE:
        op_txt = ">=";
        break;

    default:
        op_txt = "==";
        break;
}

              generarTemporal(&$$, TIPO_NEUTRO);

              emitirCuadruplo(
                  op_txt,
                  $1.dir,
                  $3.dir,
                  $$.dir
              );
          }
      }
    ;


/* ==========================================
   5. OPERADORES RELACIONALES
   ========================================== */

op_relacional
    : TOK_EQ
      {
          $$ = OP_EQ;
      }

    | TOK_NEQ
      {
          $$ = OP_NEQ;
      }

    | TOK_MENOR
      {
          $$ = OP_LT;
      }

    | TOK_MENOR_IG
      {
          $$ = OP_LE;
      }

    | TOK_MAYOR
      {
          $$ = OP_GT;
      }

    | TOK_MAYOR_IG
      {
          $$ = OP_GE;
      }
    ;


/* ==========================================
   6. EXPRESIONES ARITMÉTICAS Y BIT A BIT
   ========================================== */

expr
    /* SUMA */
    : expr TOK_SUMA expr
      {
          TipoDato t = verificar_aritmetica(
              $1.tipo,
              $3.tipo
          );

          if (t == TIPO_ERROR) {

              if (
                  $1.tipo != TIPO_ERROR &&
                  $3.tipo != TIPO_ERROR
              ) {
                  error_semantico(
                      "Tipos incompatibles en suma '+'"
                  );
              }

              marcar_expr_error(&$$);

          } else {

              generarTemporal(&$$, t);

              emitirCuadruplo(
                  "+",
                  $1.dir,
                  $3.dir,
                  $$.dir
              );
          }
      }

    /* RESTA */
    | expr TOK_RESTA expr
      {
          TipoDato t = verificar_aritmetica(
              $1.tipo,
              $3.tipo
          );

          if (t == TIPO_ERROR) {

              if (
                  $1.tipo != TIPO_ERROR &&
                  $3.tipo != TIPO_ERROR
              ) {
                  error_semantico(
                      "Tipos incompatibles en resta '-'"
                  );
              }

              marcar_expr_error(&$$);

          } else {

              generarTemporal(&$$, t);

              emitirCuadruplo(
                  "-",
                  $1.dir,
                  $3.dir,
                  $$.dir
              );
          }
      }

    /* AND */
    | expr TOK_ALEAR expr
      {
          TipoDato t = verificar_bitwise(
              $1.tipo,
              $3.tipo
          );

          if (t == TIPO_ERROR) {

              marcar_expr_error(&$$);

          } else {

              generarTemporal(&$$, t);

              emitirCuadruplo(
                  "alear",
                  $1.dir,
                  $3.dir,
                  $$.dir
              );
          }
      }

    /* XOR */
    | expr TOK_DESVIAR expr
      {
          TipoDato t = verificar_bitwise(
              $1.tipo,
              $3.tipo
          );

          if (t == TIPO_ERROR) {

              marcar_expr_error(&$$);

          } else {

              generarTemporal(&$$, t);

              emitirCuadruplo(
                  "desviar",
                  $1.dir,
                  $3.dir,
                  $$.dir
              );
          }
      }

    /* OR */
    | expr TOK_MEZCLAR expr
      {
          TipoDato t = verificar_bitwise(
              $1.tipo,
              $3.tipo
          );

          if (t == TIPO_ERROR) {

              marcar_expr_error(&$$);

          } else {

              generarTemporal(&$$, t);

              emitirCuadruplo(
                  "mezclar",
                  $1.dir,
                  $3.dir,
                  $$.dir
              );
          }
      }

    /* ======================================
       7. MENOS UNARIO
       ====================================== */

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

              marcar_expr_error(&$$);

          } else {

              if ($2.es_literal) {

                  /*
                   * Conservamos el valor negativo
                   * directamente como literal.
                   */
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

                  /*
                   * Para variables y expresiones
                   * generamos un temporal.
                   */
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

    /* ======================================
       8. EXPRESIONES ENTRE PARÉNTESIS
       ====================================== */

    | TOK_PAR_IZQ expr TOK_PAR_DER
      {
          $$ = $2;
      }

    /* ======================================
       9. IDENTIFICADORES
       ====================================== */

    | TOK_ID
      {
          EntradaSimbolo *sim = buscar_variable($1);

          strncpy(
              $$.dir,
              $1,
              MAX_LEXEMA - 1
          );

          $$.dir[MAX_LEXEMA - 1] = '\0';

          $$.es_literal = false;
          $$.valor = 0;

          if (sim == NULL) {

              error_semantico(
                  "Variable no declarada en expresión"
              );

              marcar_expr_error(&$$);

          } else {

              $$.tipo = sim->tipo;
          }
      }

    /* ======================================
       10. LITERALES NUMÉRICOS
       ====================================== */

    | TOK_NUM
      {
          snprintf(
              $$.dir,
              MAX_LEXEMA,
              "%lld",
              $1
          );

          $$.es_literal = true;
          $$.valor = $1;

          /*
           * Verificamos el rango permitido:
           * 0 a 255.
           */
          if (!verificar_rango_literal($1)) {

              error_semantico(
                  "Constante fuera del rango de 8 bits (0 a 255)"
              );

              marcar_expr_error(&$$);

          } else {

              /*
               * 0..127: literal neutro.
               * 128..255: literal unsigned.
               */
              $$.tipo = ($1 <= 127)
                          ? TIPO_NEUTRO
                          : TIPO_RESERVA;
          }
      }
    ;

%%

/* ==========================================
   11. MANEJO DE ERRORES SINTÁCTICOS
   ========================================== */

void yyerror(const char *s) {

    fprintf(
        stderr,
        "Error sintáctico (línea %d): %s cerca de '%s'\n",
        yylineno,
        s,
        yytext
    );

    errores_sintacticos++;
}

/* ==========================================
   12. FUNCIÓN PRINCIPAL
   ========================================== */

int main(void) {

    inicializar_tablas();
    inicializarTAC();

    yyparse();

    if (
        errores_lexicos == 0 &&
        errores_sintacticos == 0 &&
        errores_semanticos == 0
    ) {

        imprimirTAC();

        printf("\nCompilación exitosa.\n");

        return 0;
    }

    fprintf(
        stderr,
        "\nCompilación fallida (léxicos: %d, sintácticos: %d, semánticos: %d).\n",
        errores_lexicos,
        errores_sintacticos,
        errores_semanticos
    );

    return 1;
}
