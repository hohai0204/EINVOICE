CLASS zcl_einv_virtual_element DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_sadl_exit .
    INTERFACES if_sadl_exit_calc_element_read .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_EINV_VIRTUAL_ELEMENT IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~calculate.
    LOOP AT it_requested_calc_elements INTO DATA(ld_virtual_field).
      LOOP AT ct_calculated_data ASSIGNING FIELD-SYMBOL(<ls_calculated_data>).
        DATA(ld_tabix) = sy-tabix.
        ASSIGN COMPONENT ld_virtual_field OF STRUCTURE <ls_calculated_data> TO FIELD-SYMBOL(<ld_field>).

        DATA(ls_original) = CORRESPONDING zi_einv_sd_doc_i( it_original_data[ ld_tabix ] ).
        <ld_field> = 'PRODUCTBASICDATATEXT'.
*            IF ls_original-partner = '1000000002'.
*              <ld_field> = 999.
*
*            ELSE.
*              SELECT FROM zbs_dmo_position
*                FIELDS COUNT( * )
*                WHERE document = @ls_original-document
*                INTO @<ld_field>.
*
*            ENDIF.
      ENDLOOP.
*      CASE ld_virtual_field.
*        WHEN 'PRODUCTBASICDATATEXT'.
*
*      ENDCASE.



    ENDLOOP.
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
  ENDMETHOD.
ENDCLASS.
