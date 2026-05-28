CLASS zbp_r_einv_connect DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF zr_einv_connect .

  PUBLIC SECTION.
    CLASS-METHODS:
      encode_credentials
        IMPORTING iv_raw            TYPE string
        RETURNING VALUE(rv_encoded) TYPE string,

      decode_credentials
        IMPORTING iv_encoded    TYPE string
        RETURNING VALUE(rv_raw) TYPE string.
  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZBP_R_EINV_CONNECT IMPLEMENTATION.


  METHOD decode_credentials.
    DATA: lv_key     TYPE string,
          lv_raw     TYPE string,
          lv_decoded TYPE string.
    "TKZ100
    "lv_key = |{ sy-sysid }{ sy-mandt }|.
    lv_decoded = cl_web_http_utility=>decode_base64(
      EXPORTING
        encoded = iv_encoded
    ).

    SPLIT lv_decoded AT '_' INTO lv_raw lv_key.

    rv_raw = lv_raw.
  ENDMETHOD.


  METHOD encode_credentials.
    DATA lv_key       TYPE string.
    " TODO: variable is assigned but never used (ABAP cleaner)
    DATA lv_unencoded TYPE string.
    DATA: lv_encoded TYPE string.

    " TKZ100
    lv_key = |{ sy-sysid }{ sy-mandt }|.

    lv_unencoded = |{ iv_raw }_{ lv_key }|.
    lv_encoded = cl_web_http_utility=>encode_base64(
      EXPORTING
        unencoded = lv_unencoded
    ).

    rv_encoded = lv_encoded.
  ENDMETHOD.
ENDCLASS.
