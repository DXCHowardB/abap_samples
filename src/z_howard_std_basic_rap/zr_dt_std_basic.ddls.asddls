@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: '##GENERATED ZDT_STD_BASIC'
define root view entity ZR_DT_STD_BASIC
  as select from zdt_std_basic
{
  key sample_uuid as SampleUUID,
  sample_field1 as SampleField1,
  sample_field2 as SampleField2,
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
