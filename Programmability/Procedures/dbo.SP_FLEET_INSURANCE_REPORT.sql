SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_FLEET_INSURANCE_REPORT]
(
	@FromDate AS datetime,
	@ToDate AS datetime,
	@CostCentreIDs as nvarchar(max)
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2022/04/07
Last modified by  :     
Last modified     :     
Comments		  :		
***************************************************************************/
BEGIN

	select fd.fleetID,cc.Value CostCentreName,fd.ObjectID,fd.RegNum,
	ct.Value FleetClaimTypeName,fc.ClaimDate,cs.Value FleetClaimStatusName,
	fc.RepairCost,fc.ExcessAmount,fc.ClaimDescription
	from FleetDetails fd
	left join Lookup st on fd.StatusID=st.LookupID
	left join Lookup cc on fd.CostCentreID=cc.LookupID
	left join FleetInsuranceClaim fc on fd.fleetID=fc.fleetID
	left join Lookup ct on fc.FleetClaimTypeID=ct.LookupID
	left join Lookup cs on fc.FleetClaimStatusID=cs.LookupID
	where (isnull(@CostCentreIDs,'')='' OR CharIndex(',' + convert(varchar,fd.CostCentreID) +',' ,  ',' + @CostCentreIDs + ',') > 0) and
	(@FromDate is null or fc.ClaimDate>=@FromDate) and
	(@ToDate is null or fc.ClaimDate<=@ToDate)
END
GO