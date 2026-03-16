@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZR_DT_RAP_SAVE_API'
@ObjectModel.semanticKey: [ 'SerialNumber', 'DefectNumber' ]
define root view entity ZC_DT_RAP_SAVE_API
  provider contract transactional_query
  as projection on ZR_DT_RAP_SAVE_API
{
  key SerialNumber,
  key DefectNumber,
  LocalLastChangedAt
  
}
