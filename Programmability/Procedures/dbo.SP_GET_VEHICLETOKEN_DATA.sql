SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_VEHICLETOKEN_DATA] 
(
	@ID AS INT,
	@IsFleetFine AS bit
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2023/07/12
Last modified by  :     hashir
Last modified     :     2024/07/31
Comments		  :		Check id is fleet id or fleet fine id 
***************************************************************************/
BEGIN
Declare @VehicleTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Vehicle')
if @IsFleetFine = 1
 BEGIN
  set @ID = (select Top 1 FleetID from FleetFine where FleetFineID=@ID)
 END

;WITH cte AS
(
   SELECT fh.*,
   LAG(fh.CloseReadingNum) OVER (PARTITION BY isnull(od.Description,fh.Description) ORDER BY fh.ReadingDate asc,fh.CloseReadingNum asc) as PreviousReading,
   od.Description as ODODescription,
		 ROW_NUMBER() OVER (PARTITION BY fh.FleetID ORDER BY fh.ReadingDate DESC) AS rn
   FROM FleetODOAndHours fh
   join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID
   where od.ODODescTypeID=@VehicleTypeID and fh.FleetID=@ID
)
SELECT FleetID,ODODescriptionID,CloseReadingNum,ReadingDate,ODODescription,PreviousReading,CloseReadingNum-isnull(PreviousReading,0) LatestDistance into #LastODOKms
FROM cte
WHERE rn =1
 
 select 
bd.fleetID as FleetID,
bd.ObjectID,
bd.RegNum,
odokm.CloseReadingNum,
odokm.ReadingDate,
odokm.LatestDistance
from FleetDetails bd
left join #LastODOKms odokm on bd.fleetID = odokm.fleetID
where bd.fleetID=@ID

END
GO