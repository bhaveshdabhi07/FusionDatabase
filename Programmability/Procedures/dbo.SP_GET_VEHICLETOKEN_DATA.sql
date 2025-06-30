SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_VEHICLETOKEN_DATA]
(
	@ID AS INT
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2023/07/12
Last modified by  :     Bhavesh Dabhi
Last modified     :     2025/06/25
Comments		  :		Added Division and Sales Region
***************************************************************************/
BEGIN
Declare @VehicleTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Vehicle')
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
ent.Company EntityName,
ec.FirstName+' '+ec.Surname EntityContactName,
iif(ast.SerialNo is null,ast.SerialNo+' - ','')+stk.StockDescription AssetName, 
bd.RegNum,
sg.Value SegmentName,
ct.Value CategoryName,
gp.Value GroupName ,
ot.Value ObjectTypeName,
mf.Value ManufacturerName,
bt.Value BodyType,
bd.Contract,
cc.Value CostCentreName,
ctt.Value as CarrierType,
bd.Length,
bd.Width,
bd.Height,
bd.Volume,
bd.GVM ,
bd.BodyMake,
bd.Tare,
bd.Payload,
bd.TyreSize,
bd.TagAxle,
bd.Tag,
bd.ServiceInterval,
bd.BrakesServInterval BrakesServIntvls,
sf.Value ShortRangeFuelTank,
lf.Value LongRangeFuelTank,
td.Value TrackingDevice,
bd.NrOfCameras,
bd.ETag,
bd.LeaseAccNo,
lt.Value LicenceTypeName,
bd.EngineNumber,
bd.ChassisNo,
bd.Eurospec,
bd.FuelSaver,
bd.ManufactureDate,
bd.LicenseExp,
st.Value StatusName,
st.LookupID as StatusID,
bd.FullDescription,
ft.Value FridgeTypeName,
fm.Value FridgeMakeName,
fs.Value FridgeSizeName,
bd.ObjectID,
bd.TrackingID,
bd.FridgeServiceInterval,
tt.Value TowTypeName,
td2.Value TrackingDevice2Name,
bd.BankFinAccNo,
bd.TrailerRegsV,
bd.TowbarTailLiftEtc,
bd.TrailerType,
bd.Year,
ws.Value WarrantyStatusName,
sp.Company ServicePartnerName,
bd.Ton,
bd.TransUnionCode,
bd.ValuationDate,
bd.TradeValue,
bd.RetailValue,
bd.BodyValue,
bd.ExtrasValue,
bd.TotalInsuredValue,
bd.AvgValExVat,
bd.SoldInfo,
bd.Total1,
bd.Total2,
ist.Value InsuranceStatusName,
sd.Value SariaName,
iwd.Value InsuredWithName,
bd.InsurancePerc,
bd.InsurancePayment,
bd.PricePaid,
bd.DepositPaid,
bd.MonthlyInstallments,
bd.FinanceStartDate,
bd.SettlementDate,
bd.MonthsToRun,
bd.StillOwe,
bd.MonthsInStock,
bd.BoughtFrom,
vo.Value VehicleOwnerGroupName,
bd.ResellValueInclVAT,
ac.Value AtClientName,
dv.Firstname+' '+dv.Surname DriverName,
fa.Firstname+' '+fa.Surname FleetAdminName,
odokm.CloseReadingNum,
odokm.ReadingDate,
odokm.LatestDistance,
div.Value as Division,
sr.Value as SalesRegion
from FleetDetails bd
left join Entity ent on ent.EntityID=bd.EntityID
left join EntityContact ec on ec.EntityContactID=bd.EntityContactID
left join AccASSET ast on bd.AssetID=ast.AssetID
left join AccStock stk on ast.StockID=stk.StockID
left join Lookup sg on bd.SegmentID=sg.LookupID
left join Lookup ct on bd.CategoryID=ct.LookupID
left join Lookup gp on bd.GroupID=gp.LookupID
left join Lookup ot on bd.ObjectTypeID=ot.LookupID
left join Lookup mf on bd.ManufacturerID=mf.LookupID
left join Lookup bt on bd.BodyTypeID=bt.LookupID
left join Lookup cc on bd.CostCentreID=cc.LookupID
left join Lookup sf on bd.ShortRangeFuelTankID=sf.LookupID
left join Lookup lf on bd.LongRangeFuelTankID=lf.LookupID
left join Lookup td on bd.TrackingDeviceID=td.LookupID
left join Lookup lt on bd.LicenceTypeID=lt.LookupID
left join Lookup st on bd.StatusID =st.LookupID
left join Lookup ft on bd.FridgeTypeID =ft.LookupID
left join Lookup fm on bd.FridgeMakeID =fm.LookupID
left join Lookup fs on bd.FridgeSizeID =fs.LookupID
left join Lookup tt on bd.TowTypeID =tt.LookupID
left join Lookup td2 on bd.TrackingDeviceID2=td2.LookupID
left join Lookup ws on bd.WarrantyStatusID=ws.LookupID
left join Lookup ist on bd.InsuranceStatusID=ist.LookupID
left join Lookup sd on bd.SariaID=sd.LookupID
left join Lookup iwd on bd.InsuredWithID=iwd.LookupID
left join Lookup vo on bd.VehicleOwnerGroupID=vo.LookupID
left join Lookup ac on bd.AtClientID=ac.LookupID
left join Lookup div on bd.DivisionID=div.LookupID
left join Lookup sr on bd.SalesRegionID=sr.LookupID
left join Staff dv on bd.DriverID=dv.StaffID
left join Staff fa on bd.FleetAdminID=fa.StaffID
left join Entity sp on bd.ServicePartnerID=sp.EntityID
left join #LastODOKms odokm on bd.fleetID = odokm.fleetID
left join Lookup ctt on bd.CarrierTypeID = ctt.LookupID  
where bd.fleetID=@ID
END
GO