CLASS zcl_fid_bal_log DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CONSTANTS:
      BEGIN OF object,
        fid TYPE balobj_d VALUE 'ZFID',
      END OF object.

    CONSTANTS:
      BEGIN OF subobject,
        campaign     TYPE balsubobj VALUE 'CAMPAIGN',
        decision     TYPE balsubobj VALUE 'DECISION',
        notification TYPE balsubobj VALUE 'NOTIFICATION',
        batch        TYPE balsubobj VALUE 'BATCH',
      END OF subobject.

    METHODS create_log
      IMPORTING
        iv_subobject TYPE balsubobj
        iv_extnumber TYPE balnrext OPTIONAL.

    METHODS add_info
      IMPORTING
        iv_text TYPE string.

    METHODS add_warning
      IMPORTING
        iv_text TYPE string.

    METHODS add_error
      IMPORTING
        iv_text TYPE string.

    METHODS save_log.

  PRIVATE SECTION.
    DATA mv_log_handle TYPE balloghndl.

    METHODS add_message
      IMPORTING
        iv_text  TYPE string
        iv_msgty TYPE symsgty.

ENDCLASS.


CLASS zcl_fid_bal_log IMPLEMENTATION.

  METHOD create_log.
    DATA ls_log TYPE bal_s_log.

    ls_log-object    = object-fid.
    ls_log-subobject = iv_subobject.
    ls_log-extnumber = iv_extnumber.
    ls_log-aldate     = sy-datum.
    ls_log-altime     = sy-uzeit.
    ls_log-aluser     = sy-uname.

    CALL FUNCTION 'BAL_LOG_CREATE'
      EXPORTING
        i_s_log      = ls_log
      IMPORTING
        e_log_handle = mv_log_handle
      EXCEPTIONS
        OTHERS       = 1.
  ENDMETHOD.

  METHOD add_info.
    add_message( iv_text = iv_text iv_msgty = 'I' ).
  ENDMETHOD.

  METHOD add_warning.
    add_message( iv_text = iv_text iv_msgty = 'W' ).
  ENDMETHOD.

  METHOD add_error.
    add_message( iv_text = iv_text iv_msgty = 'E' ).
  ENDMETHOD.

  METHOD add_message.
    DATA lv_probclass TYPE balprobcl.

    lv_probclass = COND #( WHEN iv_msgty = 'E' THEN '2' ELSE '4' ).

    CALL FUNCTION 'BAL_LOG_MSG_ADD_FREE_TEXT'
      EXPORTING
        i_log_handle = mv_log_handle
        i_msgty      = iv_msgty
        i_probclass  = lv_probclass
        i_text       = iv_text
      EXCEPTIONS
        OTHERS       = 1.
  ENDMETHOD.

  METHOD save_log.
    DATA lt_log_handle TYPE bal_t_logh.

    INSERT mv_log_handle INTO TABLE lt_log_handle.

    CALL FUNCTION 'BAL_DB_SAVE'
      EXPORTING
        i_t_log_handle = lt_log_handle
      EXCEPTIONS
        OTHERS         = 1.
  ENDMETHOD.

ENDCLASS.
