@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Student Attendance Root View'

define root view entity ZCIT_I_ATTEND
  as select from zcit_attend
{
  key attend_uuid           as AttendanceUUID,
      student_id            as StudentID,
      student_name          as StudentName,
      course_id             as CourseID,
      attend_date           as AttendanceDate,
      status                as Status,

      
      case status
        when 'PRESENT' then 3
        when 'LATE'    then 2
        when 'ABSENT'  then 1
        else 0
      end                   as CriticalityValue,

      start_time            as StartTime,
      end_time              as EndTime,

      /* Audit Fields */
      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt
}
