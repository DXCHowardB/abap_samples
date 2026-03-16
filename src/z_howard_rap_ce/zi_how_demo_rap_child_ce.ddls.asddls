@EndUserText.label: 'Child CE'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_RAP_DEMO_QUERY_CE'
define custom entity ZI_HOW_DEMO_RAP_CHILD_CE
{
  @UI.lineItem: [{ position: 10 }]
  key childKey    : abap.char( 25 );
  
  @UI.lineItem: [{ position: 20 }]
      parentKey   : abap.char( 25 );
  
  @UI.lineItem: [{ position: 30 }]
      itemNumber  : abap.numc( 4 );
  
  @UI.lineItem: [{ position: 40 }]      
      childField1 : abap.char( 255 );

      _Parent     : association to parent Zi_How_Demo_Rap_Ce on  $projection.parentKey  = _Parent.parentKey
                                                             and $projection.itemNumber = _Parent.itemNumber;
}
