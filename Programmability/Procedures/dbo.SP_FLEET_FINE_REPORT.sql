SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_FLEET_FINE_REPORT]
(
	@FromDate AS datetime,
	@ToDate AS datetime,
	@CostCentreIDs as nvarchar(max),
	@FineStatusIDs as nvarchar(max),
	@IsPaidFull as bit,
	@isDriverAODSigned as bit,
	@isDriverAODPaidFull as bit
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2022/04/07
Last modified by  :     dylan
Last modified     :     2024/10/16
Comments		  :		fixed SQL
***************************************************************************/
BEGIN

	select fd.fleetID,cc.Value CostCentreName,fd.ObjectID,fd.RegNum,
	ft.Value FineTypeName,ff.FineDate,ff.FineNoticeDate,ff.FineDueDate,
	ff.FineAmount,fs.Value FineStatusName,ff.IsPaidFull,lp.Value LiablePersonName,
	'' as DriverName,'' as DriverStaffNum,ff.isDriverAODSigned,ff.isDriverAODPaidFull,
	ff.FineDetails
	from FleetDetails fd
	left join Lookup st on fd.StatusID=st.LookupID
	left join Lookup cc on fd.CostCentreID=cc.LookupID
	left join FleetFine ff on fd.fleetID=ff.FleetID
	left join Lookup ft on ff.FineTypeID=ft.LookupID
	left join Lookup fs on ff.FineStatusID=fs.LookupID
	left join Lookup lp on ff.LiablePersonID=lp.LookupID
	where (isnull(@CostCentreIDs,'')='' OR CharIndex(',' + convert(varchar,fd.CostCentreID) +',' ,  ',' + @CostCentreIDs + ',') > 0) and
	(@FromDate is null or ff.FineDueDate>=@FromDate) and
	(@ToDate is null or ff.FineDueDate<=@ToDate) and
	(isnull(@FineStatusIDs,'')='' OR CharIndex(',' + convert(varchar,ff.FineStatusID) +',' ,  ',' + @FineStatusIDs + ',') > 0) and
	(@IsPaidFull is null or ff.IsPaidFull=@IsPaidFull) and
	(@isDriverAODSigned is null or ff.isDriverAODSigned=@isDriverAODSigned) and
	(@isDriverAODPaidFull is null or ff.isDriverAODPaidFull=@isDriverAODPaidFull) 
END
GO