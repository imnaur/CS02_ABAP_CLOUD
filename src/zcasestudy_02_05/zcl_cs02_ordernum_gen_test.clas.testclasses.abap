class ltcl_generator_order definition final for testing
  duration short
  risk level harmless.

  private section.
    methods:
      unique_and_format for testing raising cx_static_check.
endclass.


class ltcl_generator_order implementation.

  method unique_and_format.

    data(lv_first) = zcl_cs02_number_generator=>get_order_number(  ).
    data(lv_second) = zcl_cs02_number_generator=>get_order_number(  ).

    cl_abap_unit_assert=>assert_differs(
      EXPORTING
        act              = lv_first
        exp              = lv_second
        msg              = 'Order numbers are same!'
       level            = if_abap_unit_constant=>severity-low
    ).


    cl_abap_unit_assert=>assert_char_cp(
      EXPORTING
        act              = lv_first
        exp              = 'B+++++'
        msg              = 'Format isn''t correct'
        level            = if_abap_unit_constant=>severity-low

    ).

  endmethod.

endclass.

* '+' означает любой символ после буквы В
