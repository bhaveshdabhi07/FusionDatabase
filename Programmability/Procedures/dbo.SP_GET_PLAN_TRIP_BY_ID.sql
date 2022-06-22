SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_PLAN_TRIP_BY_ID]
@TripID int
as
select 
PT.TripID,
PT.TripName,
PT.PlanID,
PT.BayNo,
AZ.ZoneName as Route,
PT.LoadingDate,
L.Value AS TripStatus,
F.FullDescription AS Vehicle,
pd.PlanNo,
pd.PlanDescription,
pd.PlanDate,
d.Value as Division,
u.FirstName + ' ' + u.Surname as Manager,
t.Value as Type,
s.Value as PlanStatus,
Driver = JSON_VALUE(
				  REPLACE(
				  (Select _ = s.Firstname +' '+ s.Surname From TripDrivers TD 
				  Left Join Users uu on TD.DriverID = uu.UserID 
				  left join Staff S ON uu.StaffID = S.StaffID 
				  Where TD.TripID = PT.TripID FOR JSON PATH)
				  ,'"},{"_":"',', '),'$[0]._'),
CrewMember = JSON_VALUE(
				  REPLACE(
				  (Select _ = s.Firstname +' '+ s.Surname From TripCrewMembers TCM 
				  Left Join Users uu on TCM.CrewMemberID = uu.UserID 
				  left join Staff S ON uu.StaffID = S.StaffID 
				  Where TCM.TripID = PT.TripID FOR JSON PATH)
				  ,'"},{"_":"',', '),'$[0]._'),
Loader = JSON_VALUE(
				  REPLACE(
				  (Select _ = s.Firstname +' '+ s.Surname From TripLoaders TL 
				  Left Join Users uu on TL.LoaderID = uu.UserID 
				  left join Staff S ON uu.StaffID = S.StaffID 
				  Where TL.TripID = PT.TripID FOR JSON PATH)
				  ,'"},{"_":"',', '),'$[0]._'),
pd.DateCreated,
pd.DateCompleted
FROM LoadPlanTrips AS PT
LEFT OUTER JOIN LoadPlanDetails pd on PT.PlanID = pd.PlanID
LEFT OUTER JOIN dbo.EntityAddressZone AS AZ ON PT.RouteID = AZ.EntityAddressZoneID
LEFT OUTER JOIN dbo.FleetDetails AS F ON PT.VehicleID = F.fleetID
LEFT OUTER JOIN dbo.Lookup AS L ON PT.StatusID = L.LookupID
left join Users u on pd.ManagerID = u.UserID
LEFT join Staff stf on u.StaffID = stf.StaffID
left join Lookup t on pd.TypeID = t.LookupID
left join Lookup s on pd.StatusID = s.LookupID
left join Lookup d on pd.DivisionID = d.LookupID
where PT.TripID = @TripID
GO