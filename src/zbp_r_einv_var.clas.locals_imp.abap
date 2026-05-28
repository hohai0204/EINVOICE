CLASS lhc_variantitem DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS setitemline FOR DETERMINE ON SAVE
      IMPORTING keys FOR variantitem~setitemline.

ENDCLASS.

CLASS lhc_variantitem IMPLEMENTATION.

  METHOD setitemline.
*    READ ENTITIES OF zr_einv_var IN LOCAL MODE
*         ENTITY VariantItem
*         ALL FIELDS WITH CORRESPONDING #( keys )
*         RESULT DATA(lt_Items).
*    loop at lt_items assigning field-symbol(<ls_item>).
*        <ls_item>-Line = sy-tabix.
*    endloop.
*
*   modify entities of zr_einv_var in local mode
*   entity VariantItem
*   update fields ( Line )
*   with value #( for ls_item in lt_items (
*        %tky = <ls_item>-%tky
*        Line = <ls_item>-Line
*    ) ).
  ENDMETHOD.

ENDCLASS.

CLASS lhc_variant DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR variant RESULT result.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE variant.

    METHODS earlynumbering_cba_item FOR NUMBERING
      IMPORTING entities FOR CREATE variant\_item.

ENDCLASS.

CLASS lhc_variant IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.

*    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
*      INSERT VALUE #( %cid            = <ls_entity>-%cid
*                      %is_draft   = <ls_entity>-%is_draft
*                      VariantName  = <ls_entity>-VariantName )
*       INTO TABLE mapped-variant.
*
*    ENDLOOP.


    mapped-variant = CORRESPONDING #( entities ).

  ENDMETHOD.

  METHOD earlynumbering_cba_item.
    DATA: keys  TYPE TABLE FOR READ IMPORT zr_einv_var\\variant.
    DATA(et) = entities.
    DATA key_variantitem TYPE TABLE FOR MAPPED EARLY zr_einv_var\\variantitem.

    keys = VALUE #( FOR ls_entity IN entities (
        %tky = ls_entity-%tky
    ) ).

    READ ENTITIES OF zr_einv_var IN LOCAL MODE
         ENTITY variant
         BY \_item
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_items)
         FAILED failed.

    DATA: max_line TYPE zvar_line value 0.

    IF lt_items IS NOT INITIAL.
      SORT lt_items BY line DESCENDING.
      max_line = lt_items[ 1 ]-line.
    ENDIF.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
      LOOP AT <ls_entity>-%target ASSIGNING FIELD-SYMBOL(<ls_item_create>).
        INSERT VALUE #( %cid        = <ls_item_create>-%cid
                        %is_draft   = <ls_item_create>-%is_draft
                        variantname = <ls_entity>-variantname
                        line        = COND #( WHEN <ls_item_create>-%is_draft = '01'
                                              THEN max_line + 1
                                              ELSE <ls_item_create>-line ) )
               INTO TABLE mapped-variantitem.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
