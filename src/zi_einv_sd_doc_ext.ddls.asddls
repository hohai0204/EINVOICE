extend view entity zi_einv_sd_doc with
{

//  @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_VRT_EINV_SD_DOC_EXT'
//  @EndUserText.label: 'Available Seats'

  cast( 0 as abap.int4 ) as zzSeatsAvailable
}
