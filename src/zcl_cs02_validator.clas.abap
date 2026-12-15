CLASS zcl_cs02_validator DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS is_valid_email
      IMPORTING im_v_email        TYPE csequence
                im_v_regex        TYPE csequence    OPTIONAL
      RETURNING VALUE(re_v_valid) TYPE abap_boolean.

  PRIVATE SECTION.
    CONSTANTS cv_email_regex_default TYPE string
    VALUE `^[A-Za-z0-9._%+-]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,}$`.
*        VALUE `^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$`. - false

    CLASS-METHODS matches_pattern
      IMPORTING im_v_value        TYPE csequence
                im_v_regex        TYPE csequence
      RETURNING VALUE(re_v_valid) TYPE abap_boolean.

ENDCLASS.

CLASS zcl_cs02_validator IMPLEMENTATION.

  METHOD is_valid_email.

    DATA(lv_regex) = COND string( WHEN im_v_regex IS NOT INITIAL
                                    THEN condense( im_v_regex )
                                    ELSE cv_email_regex_default ).

    re_v_valid = matches_pattern(
                    im_v_value = im_v_email
                    im_v_regex = lv_regex ).

  ENDMETHOD.

  METHOD matches_pattern.

    TRY.
        re_v_valid = xsdbool( matches( val = im_v_value pcre = im_v_regex ) ).
      CATCH cx_sy_regex.
        re_v_valid = abap_false.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
