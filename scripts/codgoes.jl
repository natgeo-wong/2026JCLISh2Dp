using DrWatson
@quickactivate "2026JCLISh2Dp"

using DelimitedFiles
using ARMLive
using GOESatellites
using StatsBase

ads = ARMDataset(
    stream="sgpdlfptC1.b1",path=datadir(),
    start=Date(2022,1),stop=Date(2023,12,31)
)

dtvec = ads.start : Day(1) : ads.stop; ndays = length(dtvec)

gds16 = GOESDataset("ABI-L2-COD",sector="C",satellite=16,path=datadir())
gds19 = GOESDataset("ABI-L2-COD",sector="C",satellite=19,path=datadir())
geo  = GeoRegion("SGP",path=srcdir())
gvar = "COD"

ggrd = RegionGrid(gds19,geo); nlon,nlat = size(ggrd.lon)

sname = "SGP"; sdata = readdlm(srcdir("armstations.txt"),',')
sID = sdata[:,1]
slon = sdata[findfirst(sID .== sname),2]
slat = sdata[findfirst(sID .== sname),3]
ind  = nearest(Point2(slon,slat),ggrd)

tCOD = zeros(Float32,nlon,nlat,288)
CODARM = zeros(Float32,144,ndays)

for (ii,idt) in enumerate(dtvec)

    ds = idt < Date(2024,10,15) ? read(gds16,geo,"COD",idt,throw=false) : read(gds19,geo,"COD",idt,throw=false)
    if !isnothing(ds)
        tCOD[:,:,:] = nomissing(ds[gvar][:,:,:],0)
        dt = Dates.value.(ds["time"][:] .- DateTime(idt)) / 60 / 1000
        close(ds)

        for it = 1 : 144
            iit = (dt .>= (it-1)*10) .& (dt .< it*10)
            if isone(sum(iit))
                iCOD = @views tCOD[:,:,iit]; CODARM[it,ii] = iCOD[ind]
            elseif sum(iit) > 1
                iCOD = @views tCOD[:,:,iit]; nt = size(iCOD,3)
                iCOD = reshape(iCOD,:,nt); iCOD = @views iCOD[ind,:]
                notnan = .!isnan.(iCOD)
                if sum(notnan) > 0
                    CODARM[it,ii] = mean(iCOD[notnan])
                end
            end
        end
    end

end

fnc = datadir("$(ads.stream)-GOES_COD-$(Dates.format(ads.start,dateformat"yyyymmdd"))-$(Dates.format(ads.stop,dateformat"yyyymmdd")).nc")
if isfile(fnc); rm(fnc,force=true) end
ds = NCDataset(fnc,"c")

defDim(ds,"time",144*ndays)

nct  = defVar(ds,"time",Float64,("time",),attrib=Dict(
    "units"     => "minutes since 2022-01-01 00:00:00.0",
    "long_name" => "time",
    "calendar"  => "gregorian",
))

ncCODARM  = defVar(ds,"CODARM",Float64,("time",),attrib=Dict(
    "description"   => "Cloud Optical Depth nearest to ARM Facility",
    "standard_name" => "cloud_optical_depth",
    "units"         => "dimensionless"
))

nct.var[:] = collect(0.5 : (144*ndays)) * 10
ncCODARM[:] = CODARM

close(ds)