@EndUserText.label: 'Custom Entity'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_RAP_DEMO_QUERY_CE'
@UI.headerInfo: {
    typeName: 'Parent',
    typeNamePlural: 'Parents',
    title: {
        type: #STANDARD,
        value: 'parentKey'
    },
    description: {
        type: #STANDARD,
        value: 'itemNumber'
    }
}
define root custom entity Zi_How_Demo_Rap_Ce
{

      @UI.facet  : [{
              id : 'Parent',
              purpose    : #STANDARD,
              position   : 10,
              label      : 'Parent',
              type       :  #IDENTIFICATION_REFERENCE
          },
          {
              id : 'Childs',
              purpose    : #STANDARD,
              position   : 20,
              label      : 'Childs',
              type       :  #LINEITEM_REFERENCE,
              targetElement: '_Child'
          }]

      @UI.lineItem:[{ position: 10 }]
      @UI.identification: [{ position: 10 }]
  key parentKey  : abap.char( 25 );

      @UI.lineItem:[{ position: 20 }]
      @UI.identification: [{ position: 20 }]
  key itemNumber : abap.numc( 4 );

      @UI.lineItem:[{ position: 30 }]
      @UI.identification: [{ position: 30 }]
      itemField1 : abap.char( 255 );

      _Child     : composition of ZI_HOW_DEMO_RAP_CHILD_CE;
}
