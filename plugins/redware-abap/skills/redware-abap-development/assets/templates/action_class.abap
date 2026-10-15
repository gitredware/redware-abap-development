"! Template: action class (RW-OO-001). Replace every $PLACEHOLDER$.
"! - $PREFIX$         environment prefix for the class (RW-NAM-001), e.g. zficl
"! - $INPUT_TYPE$     DDIC structure with the operation input
"! - $CONFIG_TABLE$   Z customizing table with organisational values (RW-CFG-001)
"! - $UTILITIES$      project utilities class with get_bapiret2 (RW-MSG-001)
"! - $MSG_CLASS$      project message class
"! No COMMIT/ROLLBACK here: the caller owns the LUW (RW-LUW-001).
CLASS $prefix$_post_document DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    METHODS constructor
      IMPORTING input TYPE $input_type$.

    METHODS execute
      RETURNING VALUE(return) TYPE bapiret2_t.

  PRIVATE SECTION.

    DATA input    TYPE $input_type$.
    DATA config   TYPE $config_table$.
    DATA messages TYPE bapiret2_t.

    DATA document_header TYPE bapiache09.
    DATA account_gl      TYPE STANDARD TABLE OF bapiacgl09 WITH EMPTY KEY.
    DATA currency_amount TYPE STANDARD TABLE OF bapiaccr09 WITH EMPTY KEY.

    METHODS setup.
    METHODS check_required_fields.
    METHODS read_config.
    METHODS map_data.
    METHODS call_bapi.

    METHODS has_errors
      RETURNING VALUE(return) TYPE abap_bool.

ENDCLASS.



CLASS $prefix$_post_document IMPLEMENTATION.

  METHOD constructor.

    me->input = input.

    me->setup( ).

  ENDMETHOD.


  METHOD setup.

    me->check_required_fields( ).
    me->read_config( ).

    IF me->has_errors( ).
      RETURN.
    ENDIF.

    me->map_data( ).

  ENDMETHOD.


  METHOD execute.

    IF NOT me->has_errors( ).
      me->call_bapi( ).
    ENDIF.

    return = me->messages.

  ENDMETHOD.


  METHOD check_required_fields.

    IF me->input-company_code IS INITIAL.
      APPEND $utilities$=>get_bapiret2( id     = '$MSG_CLASS$'
                                        number = '001' "Informe a empresa.
                                        type   = 'E' ) TO me->messages.
    ENDIF.

  ENDMETHOD.


  METHOD read_config.

    SELECT SINGLE * FROM $config_table$ WHERE company_code = @me->input-company_code
                                       INTO @me->config.

    IF sy-subrc <> 0.
      APPEND $utilities$=>get_bapiret2( id     = '$MSG_CLASS$'
                                        number = '002' "Empresa &1 sem parametrização.
                                        type   = 'E'
                                        var1   = |{ me->input-company_code }| ) TO me->messages.
    ENDIF.

  ENDMETHOD.


  METHOD map_data.

    me->document_header = VALUE #( username   = sy-uname
                                   bus_act    = 'RFBU'
                                   comp_code  = me->input-company_code
                                   doc_date   = me->input-document_date
                                   pstng_date = me->input-posting_date
                                   doc_type   = me->config-document_type
                                   header_txt = me->input-header_text ).

    me->account_gl = VALUE #( ( itemno_acc = 1
                                gl_account = me->config-expense_account
                                costcenter = me->input-cost_center
                                item_text  = me->input-item_text )
                              ( itemno_acc = 2
                                gl_account = me->config-counterpart_account
                                item_text  = me->input-item_text ) ).

    me->currency_amount = VALUE #( ( itemno_acc = 1
                                     currency   = me->config-currency
                                     amt_doccur = me->input-amount )
                                   ( itemno_acc = 2
                                     currency   = me->config-currency
                                     amt_doccur = - me->input-amount ) ).

  ENDMETHOD.


  METHOD call_bapi.

    DATA bapi_messages TYPE bapiret2_t.

    CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
      EXPORTING
        documentheader = me->document_header
      TABLES
        accountgl      = me->account_gl
        currencyamount = me->currency_amount
        return         = bapi_messages.

    APPEND LINES OF bapi_messages TO me->messages.

  ENDMETHOD.


  METHOD has_errors.

    return = xsdbool( line_exists( me->messages[ type = 'E' ] ) OR
                      line_exists( me->messages[ type = 'A' ] ) ).

  ENDMETHOD.

ENDCLASS.
