*- SAP------------------------------------------------------------SAP -*
*-                         *** Redware ***                            -*
*- SAP------------------------------------------------------------SAP -*
************************************************************************
* Projeto: $PROJECT$
* Modulo / Componente: $MODULE$
*
* Report: $REPORT$
* Descrição: $DESCRIPTION$
*
* Modo Execução: [] Background * [X] Online
*
************************************************************************
* Autor: $AUTHOR$                                       Data: $DATE$
*
************************************************************************
* Modificações:
*
************************************************************************
* Template: simple ALV (RW-ALV-001/002). Replace every $PLACEHOLDER$.
* $OUTPUT_STRUCTURE$ = DDIC structure of the output (e.g. plant, material,
* material_description, material_type, unit, material_group,
* purchasing_group, status).
************************************************************************
REPORT $report$.

TABLES: $output_structure$.

DATA: plant_materials       TYPE TABLE OF marc,
      materials             TYPE SORTED TABLE OF mara WITH UNIQUE KEY matnr,
      material_descriptions TYPE SORTED TABLE OF makt WITH UNIQUE KEY matnr spras.

DATA: output TYPE TABLE OF $output_structure$.

DATA: ok_code           TYPE sy-ucomm,
      alv_grid          TYPE REF TO cl_gui_alv_grid,
      docking_container TYPE REF TO cl_gui_docking_container,
      fieldcatalog      TYPE lvc_t_fcat,
      sort              TYPE lvc_t_sort,
      variant           TYPE disvariant.


CLASS events DEFINITION.
  PUBLIC SECTION.

    METHODS handle_hotspot_click FOR EVENT hotspot_click OF cl_gui_alv_grid
      IMPORTING e_row_id e_column_id.

ENDCLASS.


CLASS events IMPLEMENTATION.

  METHOD handle_hotspot_click.

    CASE e_column_id-fieldname.

      WHEN 'MATERIAL'.
        DATA(material) = VALUE #( output[ e_row_id-index ]-material OPTIONAL ).
        IF material IS INITIAL.
          RETURN.
        ENDIF.

        SET PARAMETER ID 'MAT' FIELD material.
        SET PARAMETER ID 'MXX' FIELD 'K'.

        TRY.
            CALL TRANSACTION 'MM03' WITH AUTHORITY-CHECK AND SKIP FIRST SCREEN.
          CATCH cx_sy_authorization_error.
            MESSAGE s077(s#) WITH 'MM03' DISPLAY LIKE 'E'. "Sem autorização para a transação &.
        ENDTRY.

    ENDCASE.

  ENDMETHOD.

ENDCLASS.


SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001. "Opções de Seleção

  SELECT-OPTIONS: s_plant FOR $output_structure$-plant,
                  s_mat   FOR $output_structure$-material,
                  s_tpmat FOR $output_structure$-material_type.

SELECTION-SCREEN END OF BLOCK b1.


SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002. "Layout

  PARAMETERS: p_layout TYPE disvariant-variant.

SELECTION-SCREEN END OF BLOCK b2.


AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_layout.
  PERFORM get_layout.


START-OF-SELECTION.

  PERFORM get_data.
  PERFORM build.

  IF output IS NOT INITIAL.
    CALL SCREEN 9001.
  ELSE.
    MESSAGE s064(ab). "Não foram selecionados dados.
  ENDIF.


FORM get_data.

  CLEAR: plant_materials, materials, material_descriptions.

  " MARC: explicit field list (S/4 compatibility view, RW-SQL-005)
  SELECT matnr, werks, ekgrp FROM marc WHERE matnr IN @s_mat
                                         AND werks IN @s_plant
                                        INTO CORRESPONDING FIELDS OF TABLE @plant_materials.

  IF plant_materials IS INITIAL.
    RETURN.
  ENDIF.

  SELECT * FROM mara FOR ALL ENTRIES IN @plant_materials WHERE matnr =  @plant_materials-matnr
                                                           AND mtart IN @s_tpmat
                                                          INTO TABLE @materials.

  SELECT * FROM makt FOR ALL ENTRIES IN @plant_materials WHERE matnr = @plant_materials-matnr
                                                           AND spras = @sy-langu
                                                          INTO TABLE @material_descriptions.

ENDFORM.


FORM build.

  CLEAR output.

  LOOP AT plant_materials INTO DATA(plant_material).

    TRY.
        DATA(material) = materials[ matnr = plant_material-matnr ].
      CATCH cx_sy_itab_line_not_found.
        CONTINUE.
    ENDTRY.

    DATA(material_description) = VALUE #( material_descriptions[ matnr = plant_material-matnr
                                                                 spras = sy-langu ]-maktx OPTIONAL ).

    APPEND VALUE $output_structure$( status               = COND #( WHEN material-lvorm = abap_true THEN icon_red_light ELSE icon_green_light )
                                     plant                = plant_material-werks
                                     material             = material-matnr
                                     material_description = material_description
                                     material_type        = material-mtart
                                     unit                 = material-meins
                                     material_group       = material-matkl
                                     purchasing_group     = plant_material-ekgrp ) TO output.

  ENDLOOP.

ENDFORM.


FORM build_fieldcat.

  CLEAR fieldcatalog.

  CALL FUNCTION 'LVC_FIELDCATALOG_MERGE'
    EXPORTING
      i_structure_name       = '$OUTPUT_STRUCTURE$'
    CHANGING
      ct_fieldcat            = fieldcatalog
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  ASSIGN fieldcatalog[ fieldname = 'MATERIAL' ] TO FIELD-SYMBOL(<field>).
  IF sy-subrc = 0.
    <field>-hotspot = abap_true.
  ENDIF.

ENDFORM.


FORM build_sort.

  sort = VALUE #( ( spos = 1 fieldname = 'PLANT'    up = abap_true )
                  ( spos = 2 fieldname = 'MATERIAL' up = abap_true ) ).

ENDFORM.


FORM refresh_alv_display.

  alv_grid->get_scroll_info_via_id( IMPORTING es_row_no   = DATA(row_no)
                                              es_row_info = DATA(row_info)
                                              es_col_info = DATA(col_info) ).

  PERFORM get_data.
  PERFORM build.

  alv_grid->refresh_table_display( ).

  alv_grid->set_scroll_info_via_id( is_row_info = row_info
                                    is_col_info = col_info
                                    is_row_no   = row_no ).

ENDFORM.


FORM get_layout.

  variant = VALUE #( report = sy-repid ).

  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant         = variant
      i_save             = 'A'
      i_display_via_grid = abap_true
    IMPORTING
      es_variant         = variant
    EXCEPTIONS
      not_found          = 1
      program_error      = 2
      OTHERS             = 3.

  IF sy-subrc = 0.
    p_layout = variant-variant.
  ELSE.
    MESSAGE ID sy-msgid TYPE 'S' NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.


MODULE status_9001 OUTPUT.
  SET PF-STATUS 'PF9001'.
  SET TITLEBAR  'T9001'.
ENDMODULE.


MODULE build_alv OUTPUT.

  IF alv_grid IS BOUND.
    alv_grid->refresh_table_display( ).
    RETURN.
  ENDIF.

  docking_container = NEW cl_gui_docking_container( extension = 2500 ).
  alv_grid          = NEW cl_gui_alv_grid( i_parent = docking_container ).

  DATA(layout) = VALUE lvc_s_layo( cwidth_opt = abap_true
                                   zebra      = abap_true
                                   sel_mode   = 'A' ).

  variant = VALUE #( report   = sy-repid
                     username = sy-uname
                     variant  = p_layout ).

  PERFORM build_sort.
  PERFORM build_fieldcat.

  DATA(event_handler) = NEW events( ).
  SET HANDLER event_handler->handle_hotspot_click FOR alv_grid.

  alv_grid->set_table_for_first_display( EXPORTING is_layout       = layout
                                                   i_save          = 'A'
                                                   is_variant      = variant
                                         CHANGING  it_fieldcatalog = fieldcatalog
                                                   it_outtab       = output
                                                   it_sort         = sort ).

ENDMODULE.


MODULE user_command_9001 INPUT.

  CASE ok_code.
    WHEN 'BACK'.
      CLEAR ok_code.
      SET SCREEN 0.
    WHEN 'REFRESH'.
      CLEAR ok_code.
      PERFORM refresh_alv_display.
    WHEN OTHERS.
      CLEAR ok_code.
  ENDCASE.

ENDMODULE.

* Screen 9001 (create in SE51): one OK_CODE field, no elements needed for the
* docking container. Flow logic:
*   PROCESS BEFORE OUTPUT.
*     MODULE status_9001.
*     MODULE build_alv.
*   PROCESS AFTER INPUT.
*     MODULE user_command_9001.
