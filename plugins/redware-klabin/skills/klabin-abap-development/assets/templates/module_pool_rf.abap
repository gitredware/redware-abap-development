*======================================================================
* Main program SAPMZ$MM$$9999$ (one file per include in the system)
*======================================================================
*-----------------------------------------------------------------------
* Klabin S/A
*-----------------------------------------------------------------------
* Programa.: SAPMZ$MM$$9999$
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
INCLUDE mz$mm$$9999$top.
INCLUDE mz$mm$$9999$o01.
INCLUDE mz$mm$$9999$i01.
INCLUDE mz$mm$$9999$f01.

*======================================================================
* Include MZ$MM$$9999$TOP
*======================================================================
*&---------------------------------------------------------------------*
*& Include          MZ$MM$$9999$TOP
*&---------------------------------------------------------------------*
PROGRAM sapmz$mm$$9999$ MESSAGE-ID $message_class$.

*&---------------------------------------------------------------------*
*& Definição de constantes
*&---------------------------------------------------------------------*
CONSTANTS: c_save  TYPE sy-ucomm VALUE 'BT_SAVE',  "F1-Gravar
           c_back  TYPE sy-ucomm VALUE 'BT_BACK',  "Voltar
           c_enter TYPE sy-ucomm VALUE 'BT_ENTER'. "Enter

*&---------------------------------------------------------------------*
*& Definição de variáveis
*&---------------------------------------------------------------------*
DATA: v_ok_code TYPE sy-ucomm. "Código de função da tela

*&---------------------------------------------------------------------*
*& Definição de tabelas internas
*&---------------------------------------------------------------------*
DATA: t_$items$ TYPE HASHED TABLE OF $key_type$ WITH UNIQUE KEY table_line. "Itens lidos

*&---------------------------------------------------------------------*
*& Definição de work areas
*&---------------------------------------------------------------------*
DATA: wa_screen TYPE z$mm$e$9999$. "Campos das telas (estrutura DDIC)

*======================================================================
* Include MZ$MM$$9999$O01
*======================================================================
*&---------------------------------------------------------------------*
*& Include          MZ$MM$$9999$O01
*&---------------------------------------------------------------------*
MODULE m_status OUTPUT.

  SET PF-STATUS 'RF_GUI'.

ENDMODULE.

MODULE m_update_$screen$ OUTPUT.

* Atualiza os campos da tela de leitura
  PERFORM f_update_screen.

ENDMODULE.

*======================================================================
* Include MZ$MM$$9999$I01
*======================================================================
*&---------------------------------------------------------------------*
*& Include          MZ$MM$$9999$I01
*&---------------------------------------------------------------------*
MODULE m_read_$field$ INPUT.

  IF v_ok_code IS NOT INITIAL AND v_ok_code <> c_enter.
    RETURN.
  ENDIF.

  IF wa_screen-$field$ IS INITIAL.
    RETURN.
  ENDIF.

* Lê o valor bipado
  PERFORM f_read_$field$.

ENDMODULE.

MODULE m_user_command_$screen$ INPUT.

  DATA(vl_ok_code) = v_ok_code.
  CLEAR v_ok_code.

  CASE vl_ok_code.

    WHEN c_save.

* Grava os itens lidos
      PERFORM f_save.

    WHEN c_back.
      LEAVE PROGRAM.

    WHEN OTHERS.

  ENDCASE.

ENDMODULE.

*======================================================================
* Include MZ$MM$$9999$F01
*======================================================================
*&---------------------------------------------------------------------*
*& Include          MZ$MM$$9999$F01
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form F_READ_$FIELD$
*&---------------------------------------------------------------------*
*       Título: Lê e valida o valor bipado
*&---------------------------------------------------------------------*
FORM f_read_$field$.

  DATA: vl_error TYPE abap_bool.

* Valida o valor bipado
  PERFORM f_check_$field$ CHANGING vl_error.

  IF vl_error = abap_false.
    INSERT wa_screen-$field$ INTO TABLE t_$items$.
  ENDIF.

  CLEAR wa_screen-$field$.

ENDFORM.                    " F_READ_$FIELD$

*&---------------------------------------------------------------------*
*&      Form F_CHECK_$FIELD$
*&---------------------------------------------------------------------*
*       Título: Valida o valor bipado
*&---------------------------------------------------------------------*
* <-- c_error   Erro na validação
*----------------------------------------------------------------------*
FORM f_check_$field$ CHANGING c_error TYPE abap_bool.

  SELECT $col$ FROM $table$
    WHERE $key$ = @wa_screen-$field$
    ORDER BY $key$
    INTO @DATA(vl_$col$)
    UP TO 1 ROWS.
  ENDSELECT.

  IF sy-subrc <> 0.
    MESSAGE e$001$ INTO wa_screen-message. "$Texto SE91$

* Mostra o erro
    PERFORM f_show_message.

    c_error = abap_true.
    RETURN.
  ENDIF.

ENDFORM.                    " F_CHECK_$FIELD$

*&---------------------------------------------------------------------*
*&      Form F_SAVE
*&---------------------------------------------------------------------*
*       Título: Processa os itens lidos (dono da LUW: commit/rollback aqui)
*&---------------------------------------------------------------------*
FORM f_save.

  DATA: t_return TYPE STANDARD TABLE OF bapiret2 WITH EMPTY KEY.

  IF t_$items$ IS INITIAL.
    RETURN.
  ENDIF.

* Chama a classe de ação/BAPI (sem COMMIT dentro dela)
  " ...

  LOOP AT t_return INTO DATA(wa_return) WHERE type CA 'EA'.
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.

    MESSAGE ID wa_return-id TYPE 'E' NUMBER wa_return-number
            WITH wa_return-message_v1 wa_return-message_v2
                 wa_return-message_v3 wa_return-message_v4
            INTO wa_screen-message.

* Mostra o erro
    PERFORM f_show_message.
    RETURN.
  ENDLOOP.

  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
    EXPORTING
      wait = abap_true.

  MESSAGE s$002$ INTO wa_screen-message. "$Texto SE91$

* Mostra o sucesso e reinicia a leitura
  PERFORM f_show_message.
  CLEAR: t_$items$, wa_screen.

ENDFORM.                    " F_SAVE

*&---------------------------------------------------------------------*
*&      Form F_SHOW_MESSAGE
*&---------------------------------------------------------------------*
*       Título: Mostra a mensagem na tela de mensagem do coletor
*&---------------------------------------------------------------------*
FORM f_show_message.

  CALL FUNCTION 'RKD_WORD_WRAP'
    EXPORTING
      textline            = wa_screen-message
      outputlen           = 20
    IMPORTING
      out_line1           = wa_screen-message_line_1
      out_line2           = wa_screen-message_line_2
      out_line3           = wa_screen-message_line_3
    EXCEPTIONS
      outputlen_too_large = 1
      OTHERS              = 2.

  IF sy-subrc <> 0.
    wa_screen-message_line_1 = wa_screen-message.
  ENDIF.

  CALL SCREEN $message_screen$.

  CLEAR: wa_screen-message,
         wa_screen-message_line_1,
         wa_screen-message_line_2,
         wa_screen-message_line_3.

ENDFORM.                    " F_SHOW_MESSAGE

*&---------------------------------------------------------------------*
*&      Form F_UPDATE_SCREEN
*&---------------------------------------------------------------------*
*       Título: Atualiza os contadores da tela de leitura
*&---------------------------------------------------------------------*
FORM f_update_screen.

  wa_screen-read_count = lines( t_$items$ ).

ENDFORM.                    " F_UPDATE_SCREEN
