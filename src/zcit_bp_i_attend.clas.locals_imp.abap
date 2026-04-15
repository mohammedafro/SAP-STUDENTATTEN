CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_buffer,
             attendance TYPE zcit_attend,
             control    TYPE int1, " 1=Create, 2=Update, 3=Delete
           END OF ty_buffer.
    CLASS-DATA: mt_buffer TYPE TABLE OF ty_buffer.
ENDCLASS.

CLASS lhc_attendance DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ZCIT_I_ATTEND RESULT result.
    METHODS create FOR MODIFY IMPORTING entities FOR CREATE ZCIT_I_ATTEND.
    METHODS update FOR MODIFY IMPORTING entities FOR UPDATE ZCIT_I_ATTEND.
    METHODS delete FOR MODIFY IMPORTING keys FOR DELETE ZCIT_I_ATTEND.
    METHODS read FOR READ IMPORTING keys FOR READ ZCIT_I_ATTEND RESULT result.
    METHODS lock FOR LOCK IMPORTING keys FOR LOCK ZCIT_I_ATTEND.
ENDCLASS.

CLASS lhc_attendance IMPLEMENTATION.
  METHOD get_global_authorizations.
    result-%create = result-%update = result-%delete = if_abap_behv=>auth-allowed.
  ENDMETHOD.

  METHOD create.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).
      DATA(ls_attend) = CORRESPONDING zcit_attend( <entity> MAPPING FROM ENTITY ).
      " Manual UUID for Unmanaged
      IF ls_attend-attend_uuid IS INITIAL.
        TRY. ls_attend-attend_uuid = cl_system_uuid=>create_uuid_x16_static( ). CATCH cx_uuid_error. ENDTRY.
      ENDIF.
      ls_attend-local_created_by = sy-uname.
      GET TIME STAMP FIELD ls_attend-local_created_at.
      APPEND VALUE #( attendance = ls_attend control = 1 ) TO lcl_buffer=>mt_buffer.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).
      SELECT SINGLE * FROM zcit_attend WHERE attend_uuid = @<entity>-AttendanceUUID INTO @DATA(ls_db).
      IF sy-subrc = 0.
        IF <entity>-%control-StudentName = if_abap_behv=>mk-on. ls_db-student_name = <entity>-StudentName. ENDIF.
        IF <entity>-%control-Status = if_abap_behv=>mk-on. ls_db-status = <entity>-Status. ENDIF.
        ls_db-local_last_changed_by = sy-uname.
        GET TIME STAMP FIELD ls_db-local_last_changed_at.
        APPEND VALUE #( attendance = ls_db control = 2 ) TO lcl_buffer=>mt_buffer.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      APPEND VALUE #( attendance = VALUE #( attend_uuid = <key>-AttendanceUUID ) control = 3 ) TO lcl_buffer=>mt_buffer.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    SELECT * FROM zcit_attend FOR ALL ENTRIES IN @keys WHERE attend_uuid = @keys-AttendanceUUID INTO TABLE @DATA(lt_res).
    result = CORRESPONDING #( lt_res MAPPING TO ENTITY ).
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.
ENDCLASS.

CLASS lsc_saver DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
ENDCLASS.

CLASS lsc_saver IMPLEMENTATION.
  METHOD save.
    LOOP AT lcl_buffer=>mt_buffer ASSIGNING FIELD-SYMBOL(<buf>).
      CASE <buf>-control.
        WHEN 1. INSERT zcit_attend FROM @<buf>-attendance.
        WHEN 2. UPDATE zcit_attend FROM @<buf>-attendance.
        WHEN 3. DELETE FROM zcit_attend WHERE attend_uuid = @<buf>-attendance-attend_uuid.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.
  METHOD cleanup.
    CLEAR lcl_buffer=>mt_buffer.
  ENDMETHOD.
ENDCLASS.
