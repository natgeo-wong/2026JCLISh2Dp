using Dates
using Printf
using ARMLive
using ERA5Reanalysis

## DateString Aliasing
yrmo2dir(date::TimeType) = Dates.format(date,dateformat"yyyy/mm")
yrmo2str(date::TimeType) = Dates.format(date,dateformat"yyyymm")
yr2str(date::TimeType)   = Dates.format(date,dateformat"yyyy")
ymd2str(date::TimeType)  = Dates.format(date,dateformat"yyyymmdd")

function read_climatology(
    armID :: String,
    e5ds  :: ERA5Hourly,
    evar  :: ERA5Variable;
    days  :: Int = 0
)

    if iszero(days)
        return NCDataset(datadir("climatology",
            armID * "-" * evar.ID * "-" * 
            ymd2str(e5ds.start) * "-" * ymd2str(e5ds.stop) * ".nc"
        ))
    else
        return NCDataset(datadir("climatology",
            armID * "-" * evar.ID * "-" * 
            ymd2str(e5ds.start) * "-" * ymd2str(e5ds.stop) * "-" *
            "smooth$(@sprintf("%02d",days))days.nc"
        ))
    end

end

# struct Sh2DpDatasets
#     tropoe  :: ARMDataset
#     dlfpnt1 :: ARMDataset
#     dlstat1 :: ARMDataset
#     dlfpnt2 :: ARMDataset
#     dlstat2 :: ARMDataset
#     metstn  :: ARMDataset
#     ecorsf1 :: ARMDataset
#     ecorsf2 :: ARMDataset
#     cldodep :: ARMDataset
# end

# function armdatasets(armsite::String)
#     if armsite == "SGP"
#         armID = "sgp"
#         stnID = "C1"
#         adsstart = Date(2011)
#         adsstop  = Date(2025,12,31)
#         stnmet = "E13"
#         ecor1  = "E14"
#         ecor2 = "E14"
#         hrshift = 6
#     else
#         armID = "bnf"
#         stnID = "M1"
#         adsstart = Date(2024,10)
#         adsstop  = Date(2026,5,31)
#         stnmet = "M1"
#         ecor1 = "S13"
#         ecor2 = "S14"
#         hrshift = 5
#     end
#         Sh2DpDatasets(
#             ARMDataset(
#                 stream="$(armID)tropoe$(stnID).c1",path=datadir(),
#                 start=Date,stop=adsstop
#             ),
#             ARMDataset(
#                 stream="$(armID)dlfpt$(stnID).b1",path=datadir(),
#                 start=Date,stop=Date(2023,12,31)
#             ),
#             ARMDataset(
#                 stream="$(armID)dlprofwstats4news$(stnID).c1",path=datadir(),
#                 start=Date,stop=Date(2023,12,31)
#             ),
#             ARMDataset(
#                 stream="$(armID)dlfpt$(stnmet).b1",path=datadir(),
#                 start=Date(2024),stop=adsstop
#             ),
#             ARMDataset(
#                 stream="$(armID)dlprofwstats4news$(stnmet).c1",path=datadir(),
#                 start=Date(2024),stop=adsstop
#             ),
#             ARMDataset(
#                 stream="$(armID)met$(stnmet).b1",path=datadir(),
#                 start=Date,stop=adsstop
#             ),
#             ARMDataset(
#                 stream="$(armID)ecorsf$(ecor1).b1",path=datadir(),
#                 start=Date,stop=adsstop
#             ),
#             ARMDataset(
#                 stream="$(armID)ecorsf$(ecor2).b1",path=datadir(),
#                 start=Date,stop=adsstop
#             ),
#             ARMDataset(
#                 stream="$(armID)mfrsrcldod1min$(stnID).c1",path=datadir(),
#                 start=Date,stop=adsstop
#             )
#         )
# end