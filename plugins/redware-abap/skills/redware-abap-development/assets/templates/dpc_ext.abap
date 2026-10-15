"! Template: SEGW DPC_EXT (RW-ODT-001/002). Replace every $PLACEHOLDER$.
"! - Class name per environment pattern, never the generated ZCL_Z<project>_DPC_EXT.
"! - $ENTITY_SET$ / $ENTITY_TYPE$  entity set and entity type names from the model
"! - $INPUT_TYPE$                  DDIC structure of the deep entity
"! - $ACTION_CLASS$                action class (RW-OO-001) returning bapiret2_t
"! - $QUERY_CLASS$                 query class returning the entity set rows
"! - $FILTER_PROPERTY$             mandatory filter property
"! - $MSG_CLASS$ / $UTILITIES$     project message class / utilities class
CLASS $prefix$_dpc_ext DEFINITION
  PUBLIC
  INHERITING FROM $prefix$_dpc
  CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS /iwbep/if_mgw_appl_srv_runtime~create_deep_entity REDEFINITION.

  PROTECTED SECTION.
    METHODS $entity_set$_get_entityset REDEFINITION.

  PRIVATE SECTION.
    DATA message_container TYPE REF TO /iwbep/if_message_container.

    METHODS send_logs_to_front
      IMPORTING entity_type TYPE string
                msgs        TYPE bapiret2_t.

    METHODS raise_business_error
      IMPORTING messages TYPE bapiret2_t
      RAISING   /iwbep/cx_mgw_busi_exception.

    METHODS has_errors
      IMPORTING messages      TYPE bapiret2_t
      RETURNING VALUE(return) TYPE abap_bool.

ENDCLASS.



CLASS $prefix$_dpc_ext IMPLEMENTATION.

  METHOD /iwbep/if_mgw_appl_srv_runtime~create_deep_entity.

    DATA: input    TYPE $input_type$,
          messages TYPE bapiret2_t.

    TRY.
        CASE io_tech_request_context->get_entity_set_name( ).

          WHEN '$ENTITY_SET$'.

            io_data_provider->read_entry_data( IMPORTING es_data = input ).

            messages = NEW $action_class$( input )->execute( ).

            IF me->has_errors( messages ).
              CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
            ELSE.
              CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
                EXPORTING
                  wait = abap_true.
            ENDIF.

            me->copy_data_to_ref( EXPORTING is_data = input
                                  CHANGING  cr_data = er_deep_entity ).

          WHEN OTHERS.

            RAISE EXCEPTION TYPE /iwbep/cx_mgw_tech_exception
              EXPORTING
                textid = /iwbep/cx_mgw_tech_exception=>internal_error.

        ENDCASE.

      CATCH /iwbep/cx_mgw_tech_exception INTO DATA(technical_error).
        RAISE EXCEPTION technical_error.

      CATCH cx_root INTO DATA(unexpected_error).
        RAISE EXCEPTION TYPE /iwbep/cx_mgw_tech_exception
          EXPORTING
            textid   = /iwbep/cx_mgw_tech_exception=>internal_error
            previous = unexpected_error.

    ENDTRY.

    me->send_logs_to_front( entity_type = '$ENTITY_TYPE$'
                            msgs        = messages ).

    IF me->has_errors( messages ).
      me->raise_business_error( messages ).
    ENDIF.

  ENDMETHOD.


  METHOD $entity_set$_get_entityset.

    DATA(filters) = io_tech_request_context->get_filter( )->get_filter_select_options( ).

    DATA(period) = VALUE /iwbep/t_cod_select_options( filters[ property = '$FILTER_PROPERTY$' ]-select_options OPTIONAL ).

    IF period IS INITIAL.
      me->raise_business_error( VALUE #( ( $utilities$=>get_bapiret2( id     = '$MSG_CLASS$'
                                                                      number = '001' "Informe o período.
                                                                      type   = 'E' ) ) ) ).
    ENDIF.

    TRY.
        et_entityset = NEW $query_class$( )->get( period = period ).
      CATCH cx_root INTO DATA(unexpected_error).
        RAISE EXCEPTION TYPE /iwbep/cx_mgw_tech_exception
          EXPORTING
            textid   = /iwbep/cx_mgw_tech_exception=>internal_error
            previous = unexpected_error.
    ENDTRY.

    IF io_tech_request_context->has_inlinecount( ) = abap_true.
      es_response_context-inlinecount = lines( et_entityset ).
    ENDIF.

    " Small result sets only; for large volumes push $top/$skip to the database (RW-ODT-002).
    /iwbep/cl_mgw_data_util=>paging( EXPORTING is_paging = is_paging
                                     CHANGING  ct_data   = et_entityset ).

  ENDMETHOD.


  METHOD send_logs_to_front.

    IF me->message_container IS NOT BOUND.
      me->message_container = me->mo_context->get_message_container( ).
    ENDIF.

    IF msgs IS INITIAL.
      RETURN.
    ENDIF.

    DATA(messages) = msgs.

    SORT messages BY id type number message_v1 message_v2 message_v3 message_v4.
    DELETE ADJACENT DUPLICATES FROM messages COMPARING id type number message_v1 message_v2 message_v3 message_v4.

    me->message_container->add_messages_from_bapi( iv_entity_type            = entity_type
                                                   it_bapi_messages          = messages
                                                   iv_add_to_response_header = abap_true ).

  ENDMETHOD.


  METHOD raise_business_error.

    IF me->message_container IS NOT BOUND.
      me->message_container = me->mo_context->get_message_container( ).
    ENDIF.

    DATA(error_texts) = VALUE string_table( FOR message IN messages WHERE ( type = 'E' OR type = 'A' )
                                            ( CONV string( message-message ) ) ).

    RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
      EXPORTING
        textid            = /iwbep/cx_mgw_busi_exception=>business_error_unlimited
        message_unlimited = concat_lines_of( table = error_texts sep = ` | ` )
        message_container = me->message_container.

  ENDMETHOD.


  METHOD has_errors.

    return = xsdbool( line_exists( messages[ type = 'E' ] ) OR
                      line_exists( messages[ type = 'A' ] ) ).

  ENDMETHOD.

ENDCLASS.
