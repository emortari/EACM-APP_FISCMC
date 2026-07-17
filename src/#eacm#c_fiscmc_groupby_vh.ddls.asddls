@EndUserText.label: 'Raggruppa per fornitore - value help'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.resultSet.sizeCategory: #XS
define view entity /EACM/C_FISCMC_GROUPBY_VH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
    p_domain_name: '/EACM/TRUE_FALSE' )
{
  @Search.defaultSearchElement: true
  @ObjectModel.text.element: ['GroupBySupplierText']
  @UI.textArrangement: #TEXT_ONLY
  key value_low as GroupBySupplier,

  @Search.defaultSearchElement: true
  text          as GroupBySupplierText
}
where language = $session.system_language

