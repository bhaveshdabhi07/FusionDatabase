SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[LoadingTripList]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@Status int  = null,
@PlanID int  = null
)
AS
/***************************************************************************
Created by        :     Bhavesh	Dabhi
Created date      :		13/03/2019
Last modified by  :     Bhavesh Dabhi
Last modified     :     2020/10/14
Comments		  :		Added Timeline status and timeline date filters
***************************************************************************/
SET ARITHABORT ON

BEGIN

SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @Order = 0 THEN ISNULL(X.LoadingDate,X.TripID) END desc,
CASE WHEN @Order = 1 AND @Column = 'route' THEN X.Route END,
CASE WHEN @Order = 2 AND @Column = 'route' THEN X.Route END desc,
CASE WHEN @Order = 1 AND @Column = 'status' THEN X.StatusName END,
CASE WHEN @Order = 2 AND @Column = 'status' THEN X.StatusName END desc,
CASE WHEN @Order = 1 AND @Column = 'vehicle' THEN X.Vehicle END,
CASE WHEN @Order = 2 AND @Column = 'vehicle' THEN X.Vehicle END desc
) AS [Key],*
FROM
(
SELECT
PT.TripID,
PT.TripName,
PT.PlanID,
PT.BayNo,
PT.RouteID,
AZ.ZoneName as Route,
PT.LoadingDate,
PT.StatusID,
L.Value AS StatusName,
L.Colour as StatusColor,
PT.VehicleID,
F.FullDescription AS Vehicle
FROM LoadPlanTrips AS PT
LEFT OUTER JOIN dbo.EntityAddressZone AS AZ ON PT.RouteID = AZ.EntityAddressZoneID
LEFT OUTER JOIN dbo.FleetDetails AS F ON PT.VehicleID = F.fleetID
LEFT OUTER JOIN dbo.Lookup AS L ON PT.StatusID = L.LookupID
WHERE
(PT.BayNo = @Status) AND
(PT.PlanID = @PlanID)

)X
) outtbl


SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@end + @Start) OR @end = -1)

If (OBJECT_ID('tempdb..#tmptbl') Is Not Null)
Begin
Drop Table #tmptbl
End


END

SET ARITHABORT OFF
GO