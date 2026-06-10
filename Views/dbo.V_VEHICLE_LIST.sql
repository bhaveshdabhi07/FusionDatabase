SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_VEHICLE_LIST]
AS
SELECT 
FD.fleetID as ID,
a.SerialNo as [VehicleRegNo],
LM.Value as [VehicleMake],
FD.VehicleModel collate Database_Default as [VehicleModel],
FD.IsInActive
FROM FleetDetails FD
LEFT JOIN AccASSET a
	ON FD.AssetID  = a.AssetID 
LEFT JOIN Lookup LM
	ON FD.VehicleMakeID = LM.LookupID
GO