SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Medical_Expiry_Dates]
(
	@ExpiryDate datetime,
	@ReportTypes nvarchar(100),
	@Divisions nvarchar(500),
	@IsAlreadyExpired bit
)
AS
BEGIN
	Declare @SancPermitTypeID int=(select top 1 LookupID from Lookup where Class='PermitType' and Value='Sanc')
	Declare @PermitTypeID int=(select top 1 LookupID from Lookup where Class='PermitType' and Value='Permit')
	Declare @IndemnityPermitTypeID int=(select top 1 LookupID from Lookup where Class='PermitType' and Value='Indemnity')

	SELECT 
	sf.StaffNum StaffNo,
	sf.Firstname+' '+sf.Surname Staff,
	dv.Value Division,
	bu.Value BusinessUnit,
	sn.PermitValue SancNo,
	sn.ExpiryDate SancExpiryDate,
	IIF(sn.ExpiryDate IS NOT NULL,IIF(sn.ExpiryDate<=CONVERT(date, GETDATE()),'Expired','Valid'),'') SancStatus,
	ind.PermitValue IndemnityNo,
	ind.ExpiryDate IndemnityExpiryDate,
	IIF(ind.ExpiryDate IS NOT NULL,IIF(ind.ExpiryDate<=CONVERT(date, GETDATE()),'Expired','Valid'),'') IndemnityStatus,
	pn.PermitValue PermitNo,
	pn.ExpiryDate PermitExpiryDate,
	IIF(pn.ExpiryDate IS NOT NULL,IIF(pn.ExpiryDate<=CONVERT(date, GETDATE()),'Expired','Valid'),'') PermitStatus
	from Staff sf
	LEFT JOIN StaffPermits sn on sf.StaffID=sn.StaffID and sn.PermitTypeID=@SancPermitTypeID
	LEFT JOIN StaffPermits pn on sf.StaffID=pn.StaffID and pn.PermitTypeID=@PermitTypeID
	LEFT JOIN StaffPermits ind on sf.StaffID=ind.StaffID and ind.PermitTypeID=@IndemnityPermitTypeID
	LEFT JOIN Lookup dv on sf.Departmentid=dv.LookupID
	LEFT JOIN Lookup bu on sf.JobDepartment=bu.LookupID
	where 
	(@ExpiryDate is null 
	OR (sn.ExpiryDate<GETDATE() AND sn.ExpiryDate<@ExpiryDate) 
	OR (ind.ExpiryDate<GETDATE() AND ind.ExpiryDate<@ExpiryDate)
	OR (pn.ExpiryDate<GETDATE() AND pn.ExpiryDate<@ExpiryDate))
	AND (ISNULL(@ReportTypes,'') = ''
	OR ((CharIndex(',Sanc No,' ,  ',' + @ReportTypes + ',') > 0 AND sn.ExpiryDate is not null) 
	OR (CharIndex(',Permits,' ,  ',' + @ReportTypes + ',') > 0 AND pn.ExpiryDate is not null)
	OR (CharIndex(',Indemnity,' ,  ',' + @ReportTypes + ',') > 0 AND ind.ExpiryDate is not null)))
	AND (ISNULL(@Divisions,'') = '' OR CharIndex(',' + convert(varchar,sf.Departmentid) +',' ,  ',' + @Divisions + ',') > 0)
	AND (@IsAlreadyExpired='false' OR (sn.ExpiryDate<GETDATE() OR ind.ExpiryDate<GETDATE() OR pn.ExpiryDate<GETDATE()))
END
GO