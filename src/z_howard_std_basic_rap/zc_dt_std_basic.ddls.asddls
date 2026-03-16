@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZR_DT_STD_BASIC'
define root view entity ZC_DT_STD_BASIC
  provider contract transactional_query
  as projection on ZR_DT_STD_BASIC
{
  key SampleUUID,
  SampleField1,
  SampleField2,
  LocalLastChangedAt
  
}
