@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: '##GENERATED ZDT_RAP_SAVE_API'
define root view entity ZR_DT_RAP_SAVE_API
  as select from zdt_rap_save_api
{
  key serial_number as SerialNumber,
  key defect_number as DefectNumber,
  @Semantics.user.createdBy: true
  local_created_by as LocalCreatedBy,
  @Semantics.systemDateTime.createdAt: true
  local_created_at as LocalCreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  local_last_changed_by as LocalLastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_last_changed_at as LocalLastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt
  
}
