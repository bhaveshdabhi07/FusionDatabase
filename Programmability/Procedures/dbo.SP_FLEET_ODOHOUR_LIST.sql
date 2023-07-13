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
select odo.ODOHourID,odo.FleetID,isnull(odd.Description,odo.Description) as Description ,odo.CloseReadingNum,
isnull(ods.Value,(select value from lookup where LookupID=odo.Status )) as StatusName,
isnull(ods.Colour,'#000000') StatusColor,odo.ReadingDate,
LAG(odo.CloseReadingNum) OVER (PARTITION BY isnull(odd.Description,odo.Description) ORDER BY odo.ReadingDate asc,odo.CloseReadingNum asc) PreviousReading into #FleetODOHours
from FleetODOAndHours odo
left join ODODescription odd on odo.ODODescriptionID=odd.ODODescriptionID
left join Lookup ods on odd.ODODescStatusID=ods.LookupID
where odo.FleetID=@FleetID

Declare @Count int=0;
select @Count=COUNT(ODOHourID) from #FleetODOHours

Declare @Distance int=0
select TOP 1  @Distance= (CloseReadingNum-isnull(PreviousReading,0)) from #FleetODOHours
order by ReadingDate desc,CloseReadingNum desc

select @Count [RowCount],@Distance [Total],*,CloseReadingNum-isnull(PreviousReading,0) Distance from #FleetODOHours
order by ReadingDate desc,CloseReadingNum desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
End
GO