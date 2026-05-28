class lcl_epoch definition .

  public section.

    class-methods get_time
      returning
        value(value) type char13 .
  protected section.
  private section.
endclass.

class lcl_epoch implementation.

* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Static Public Method ZCL_EPOCH=>GET_TIME
* +-------------------------------------------------------------------------------------------------+
* | [<-()] VALUE                          TYPE        NUMC13
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method get_time.

    data time type tzntstmpl.
    data str1 type string.
    data str2 type string.
    data tstmp1 type p.
    data tstmp2 type p.
    data secs type tzntstmpl.

    get time stamp field time.

    tstmp1 = time.
    tstmp2 = '19700101000000'.

    try.
        secs = cl_abap_tstmp=>subtract(
          tstmp1 = tstmp1
          tstmp2 = tstmp2
        ).
      ##NO_HANDLER
      catch cx_parameter_invalid_range .
      ##NO_HANDLER
      catch cx_parameter_invalid_type .
    endtry.

    str1 = secs.
    str2 = time.

*    value = str1(10) && str2+15(3). "Milisecond

    value = str1(10). "Second

  endmethod.
endclass.
