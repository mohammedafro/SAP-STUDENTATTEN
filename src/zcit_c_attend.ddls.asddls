@EndUserText.label: 'Attendance Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZCIT_C_ATTEND
  provider contract transactional_query
  as projection on ZCIT_I_ATTEND
{
    key AttendanceUUID,

    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.8
    StudentID,

    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.8
    StudentName,

    CourseID,
    AttendanceDate,

    /* Linking the Dropdown Value Help */
    @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCIT_I_STATUS_VH', element: 'Status' } }]
    Status,

    CriticalityValue,
    StartTime,
    EndTime,
    LocalLastChangedBy,
    LocalLastChangedAt
}
