using DrWatson
@quickactivate "2026JCLISh2Dp"

using ARMLive

include(srcdir("common.jl"))

yr = parse(Int,ARGS[1])
adslist = armdatasets("SGP")

for yr = 2011 : 2025, mo = 4 : 9
    ads = ARMDataset(
        stream = adslist.tropoe.stream, path = datadir(),
        start = Date(yr,mo,1), stop = Date(yr,mo,daysinmonth(yr,mo))
    )
    download(ads,interactive=false)
end