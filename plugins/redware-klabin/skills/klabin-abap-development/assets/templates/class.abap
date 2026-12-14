"! <p class="shorttext synchronized">$Descrição curta$</p>
"! Klabin S/A - $MODULE$ - $ID$
"! Autor: $AUTHOR$ / $COMPANY$ - Data: $DD/MM/YYYY$
"! Histórico:
"!   $DD/MM/YY$ $INITIALS$ $ID$ - Desenvolvimento inicial
"! Não faz COMMIT: o chamador (report, módulo RF, job, DPC_EXT) é dono da LUW.
CLASS zcl_$mm$_$name$ DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_item,
             $field$ TYPE $type$,
           END OF ty_item,
           ty_t_item TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.

    CONSTANTS: c_$name$ TYPE $type$ VALUE '$value$'. "$Descrição técnica$

    "! $O que o método faz$
    METHODS process
      IMPORTING i_items         TYPE ty_t_item
      RETURNING VALUE(r_return) TYPE bapiret2_t.

  PRIVATE SECTION.

    DATA: t_items TYPE ty_t_item. "Itens em processamento

    METHODS validate
      IMPORTING i_item          TYPE ty_item
      RETURNING VALUE(r_return) TYPE bapiret2_t.

ENDCLASS.



CLASS zcl_$mm$_$name$ IMPLEMENTATION.

  METHOD process.

    t_items = i_items.

    LOOP AT t_items INTO DATA(wa_item).
      DATA(t_errors) = validate( wa_item ).
      IF t_errors IS NOT INITIAL.
        APPEND LINES OF t_errors TO r_return.
        CONTINUE.
      ENDIF.

      " Chamada da BAPI/função standard, sem COMMIT
    ENDLOOP.

  ENDMETHOD.


  METHOD validate.

    DATA: vl_$name$ TYPE $type$.

    SELECT SINGLE $col$ FROM $table$
      WHERE $full_key$ = @i_item-$field$
      INTO @vl_$name$.

    IF sy-subrc <> 0.
      MESSAGE e$001$($message_class$) WITH i_item-$field$ INTO DATA(vl_message). "$Texto SE91$
      APPEND VALUE #( type       = sy-msgty
                      id         = sy-msgid
                      number     = sy-msgno
                      message    = vl_message
                      message_v1 = sy-msgv1 ) TO r_return.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
