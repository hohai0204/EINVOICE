CLASS lhc_zr_einv_connect DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR connect
        RESULT result,
      encryptpassword FOR DETERMINE ON SAVE
        IMPORTING keys FOR connect~encryptpassword,
      healtycheck FOR MODIFY
        IMPORTING keys FOR ACTION connect~healtycheck.
ENDCLASS.

CLASS lhc_zr_einv_connect IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD encryptpassword.
    READ ENTITIES OF zr_einv_connect IN LOCAL MODE
      ENTITY connect
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_connect).

    DELETE lt_connect WHERE passint IS INITIAL.
    CHECK lt_connect IS NOT INITIAL.

    MODIFY ENTITIES OF zr_einv_connect IN LOCAL MODE
           ENTITY connect
           UPDATE FIELDS ( passint )
           WITH VALUE #( FOR ls_connect IN lt_connect
                         ( %tky    = ls_connect-%tky
                           passint = zbp_r_einv_connect=>encode_credentials( iv_raw = CONV #( ls_connect-passint ) ) ) )
           " TODO: variable is assigned but never used (ABAP cleaner)
           MAPPED DATA(lt_mapped)
           " TODO: variable is assigned but never used (ABAP cleaner)
           FAILED DATA(lt_failed)
           " TODO: variable is assigned but never used (ABAP cleaner)
           REPORTED DATA(lt_reported).


  ENDMETHOD.

  METHOD healtycheck.
    READ ENTITIES OF zr_einv_connect IN LOCAL MODE
      ENTITY connect
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_connect).

    DELETE lt_connect WHERE zdomain IS INITIAL OR userint IS INITIAL OR passint IS INITIAL.
    CHECK lt_connect IS NOT INITIAL.

    DATA(ls_connect) = lt_connect[ 1 ].

    DATA:
      lo_einvoice TYPE REF TO zcl_einvoice,
      lv_raw_pw   TYPE string.
    lv_raw_pw = zbp_r_einv_connect=>decode_credentials( iv_encoded = CONV #( ls_connect-passint ) ).
    lo_einvoice = NEW #( i_company = CONV #( ls_connect-CompanyCode ) )."ViHT9/15.04.2026/Update E-Invoice Easy connect company code
    lo_einvoice->health_check(
      EXPORTING
        iv_url     = CONV #( ls_connect-zdomain )
        iv_user    = CONV #( ls_connect-userint )
        iv_pass    =  lv_raw_pw
      IMPORTING
        ev_success = DATA(lv_success)
        ev_message = DATA(lv_message)
    ).

    IF lv_success = abap_true.
      APPEND VALUE #( %msg        = new_message_with_text( severity = if_abap_behv_message=>severity-success
                                                           text     = lv_message ) )
             TO reported-connect.
    ELSE.
      APPEND VALUE #( %tky = ls_connect-%tky ) TO failed-connect.
      APPEND VALUE #( %tky        = ls_connect-%tky
                      %state_area = 'EINV_CONNECT'
                      %msg        = new_message_with_text( text = lv_message ) )
             TO reported-connect.

    ENDIF.

  ENDMETHOD.

ENDCLASS.
