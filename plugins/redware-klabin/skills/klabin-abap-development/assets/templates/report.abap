*-----------------------------------------------------------------------
* Klabin S/A
*-----------------------------------------------------------------------
* Programa.: $PROGRAM$
* Módulo...: $MODULE$
* Transação: $TCODE$
* Descrição: $DESCRIPTION$
* Autor....: $AUTHOR$ / $COMPANY$
* Data.....: $DD/MM/YYYY$
* User Exit: N/A
*
* [HISTÓRICO]
* ======== ========== ==================================================
* Data     Autor      ID/Descrição
* ======== ========== ==================================================
* $DD/MM/YY$ $INITIALS$ $ID$ - Desenvolvimento inicial
*-----------------------------------------------------------------------
REPORT $program$ MESSAGE-ID $message_class$.

*&---------------------------------------------------------------------*
*& Declaração de tabelas transparentes
*&---------------------------------------------------------------------*
TABLES: $table$. "Referência da tela de seleção

*&---------------------------------------------------------------------*
*& Definição de tipos
*&---------------------------------------------------------------------*
TYPES: BEGIN OF ty_output, "Linha do ALV
         $field$ TYPE $type$,
       END OF ty_output,
       ty_t_output TYPE STANDARD TABLE OF ty_output WITH EMPTY KEY.

*&---------------------------------------------------------------------*
*& Definição de constantes
*&---------------------------------------------------------------------*
CONSTANTS: c_$name$ TYPE $type$ VALUE '$value$'. "$Descrição técnica$

*&---------------------------------------------------------------------*
*& Parâmetros de seleção
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-t01.
  PARAMETERS: p_$param$ TYPE $type$ OBLIGATORY.          "$Descrição$
  SELECT-OPTIONS: s_$selopt$ FOR $table$-$field$.        "$Descrição$
  PARAMETERS: cb_test AS CHECKBOX DEFAULT abap_true.     "Simulação
SELECTION-SCREEN END OF BLOCK b01.

*&---------------------------------------------------------------------*
*& Classe local da aplicação
*&---------------------------------------------------------------------*
CLASS lcl_app DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS check_screen.
    METHODS run.

  PRIVATE SECTION.
    DATA: t_output TYPE ty_t_output, "Dados do ALV
          o_alv    TYPE REF TO cl_salv_table.

    METHODS select_data
      RETURNING VALUE(r_found) TYPE abap_bool.
    METHODS display.
ENDCLASS.

CLASS lcl_app IMPLEMENTATION.

  METHOD check_screen.
    " Validações que travam só o campo informado
    IF p_$param$ IS INITIAL.
      MESSAGE e$001$. "$Texto SE91$
    ENDIF.
  ENDMETHOD.

  METHOD run.
    IF select_data( ) = abap_false.
      MESSAGE s$002$ DISPLAY LIKE 'E'. "$Nenhum registro encontrado$
      RETURN.
    ENDIF.

    display( ).
  ENDMETHOD.

  METHOD select_data.
    SELECT $field1$, $field2$
      FROM $table$
      WHERE $field1$ = @p_$param$
        AND $field2$ IN @s_$selopt$
      INTO CORRESPONDING FIELDS OF TABLE @t_output.

    r_found = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD display.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = o_alv
                                CHANGING  t_table      = t_output ).
      CATCH cx_salv_msg INTO DATA(o_error).
        MESSAGE o_error TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
    ENDTRY.

    o_alv->get_functions( )->set_all( abap_true ).
    o_alv->get_columns( )->set_optimize( abap_true ).
    o_alv->display( ).
  ENDMETHOD.

ENDCLASS.

*&---------------------------------------------------------------------*
* Evento AT SELECTION-SCREEN
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN.
  lcl_app=>check_screen( ).

*&---------------------------------------------------------------------*
* Evento START-OF-SELECTION
*&---------------------------------------------------------------------*
START-OF-SELECTION.
* Autorização da transação Z (workbook 1.20): objeto standard ou Z do módulo
  AUTHORITY-CHECK OBJECT '$AUTH_OBJECT$'
    ID '$AUTH_FIELD$' FIELD p_$param$
    ID 'ACTVT'        FIELD '03'.
  IF sy-subrc <> 0.
    MESSAGE e$003$ WITH p_$param$. "Sem autorização para &1
  ENDIF.

  NEW lcl_app( )->run( ).
