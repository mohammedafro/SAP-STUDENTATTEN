@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Status Dropdown Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZCIT_I_STATUS_VH
  as select from I_Language
{
      @UI.textArrangement: #TEXT_ONLY
  key 'PRESENT' as Status,
      'Present' as StatusText
}
union select from I_Language
{
  key 'ABSENT' as Status,
      'Absent' as StatusText
}
union select from I_Language
{
  key 'LATE' as Status,
      'Late' as StatusText
}
