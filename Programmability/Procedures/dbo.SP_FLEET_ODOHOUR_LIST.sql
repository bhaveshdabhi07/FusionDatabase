SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_FLEET_ODOHOUR_LIST]
(
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@FleetID AS INT
)
as
Begin

if @Length = -1 Set @Length = 2147483647


Declare @VehicleTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Vehicle')
Declare @FridgeTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Fridge')
select odo.ODOHourID,odo.FleetID,od.ODODescTypeID,isnull(od.Description,odo.Description) as Description,
odt.Value as DescType,
odo.CloseReadingNum,
isnull(ods.Value,(select value from lookup where LookupID=odo.Status )) as StatusName,
isnull(ods.Colour,'#000000') StatusColor,odo.ReadingDate,
LAG(odo.CloseReadingNum) OVER (PARTITION BY isnull(od.Description,odo.Description) ORDER BY odo.ReadingDate asc,odo.CloseReadingNum asc) PreviousReading into #FleetODOHours
from FleetODOAndHours odo
join ODODescription od on odo.ODODescriptionID=od.ODODescriptionID
left join Lookup ods on od.ODODescStatusID=ods.LookupID
left join Lookup odt on od.ODODescTypeID=odt.LookupID
where odo.FleetID=@FleetID

Declare @Count int=0;
select @Count=COUNT(ODOHourID) from #FleetODOHours

Declare @Distance int=0
select TOP 1  @Distance= (CloseReadingNum-isnull(PreviousReading,CloseReadingNum)) from #FleetODOHours
where ODODescTypeID=@VehicleTypeID
order by ReadingDate desc,CloseReadingNum desc

Declare @TotalKm int=0
Select TOP 1 @TotalKm=sum(fls.Total) from
(Select
FLT.FleetID,
MAX(FLT.CloseReadingNum)-MIN(FLT.CloseReadingNum) Total
From FleetODOAndHours FLT
join ODODescription od on FLT.ODODescriptionID = od.ODODescriptionID
where FLT.FleetID=@FleetID AND od.ODODescTypeID = @VehicleTypeID
Group by FLT.FleetID) fls

Declare @TotalFridgeHours int=0
Select TOP 1 @TotalFridgeHours=sum(fls.Total) from
(Select
FLT.FleetID,
MAX(FLT.CloseReadingNum)-MIN(FLT.CloseReadingNum) Total
From FleetODOAndHours FLT
join ODODescription od on FLT.ODODescriptionID = od.ODODescriptionID
where FLT.FleetID=@FleetID AND od.ODODescTypeID = @FridgeTypeID
Group by FLT.FleetID) fls

select @Count [RowCount],@Distance [Total],@TotalKm [TotalKm],@TotalFridgeHours [TotalFridgeHours],*,CloseReadingNum-isnull(PreviousReading,CloseReadingNum) Distance from #FleetODOHours
order by ReadingDate desc,CloseReadingNum desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
End
GO