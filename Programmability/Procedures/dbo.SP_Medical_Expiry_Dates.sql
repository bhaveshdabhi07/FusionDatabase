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
	SELECT 
	sf.StaffNum StaffNo,
	sf.Firstname+' '+sf.Surname Staff,
	dv.Value Division,
	bu.Value BusinessUnit,
	sf.SancNo,
	sf.SancExpiryDate,
	IIF(sf.SancExpiryDate IS NOT NULL,IIF(sf.SancExpiryDate<=GETDATE(),'Expired','Valid'),'') SancStatus,
	sf.IndemnityNo,
	sf.IndemnityExpiryDate,
	IIF(sf.IndemnityExpiryDate IS NOT NULL,IIF(sf.IndemnityExpiryDate<=GETDATE(),'Expired','Valid'),'') IndemnityStatus,
	sf.PermitNo,
	sf.PermitExpiryDate,
	IIF(sf.PermitExpiryDate IS NOT NULL,IIF(sf.PermitExpiryDate<=GETDATE(),'Expired','Valid'),'') PermitStatus
	from Staff sf
	LEFT JOIN Lookup dv on sf.Departmentid=dv.LookupID
	LEFT JOIN Lookup bu on sf.JobDepartment=bu.LookupID
	where 
	(@ExpiryDate is null 
	OR (sf.SancExpiryDate<GETDATE() AND sf.SancExpiryDate<@ExpiryDate) 
	OR (sf.IndemnityExpiryDate<GETDATE() AND sf.IndemnityExpiryDate<@ExpiryDate)
	OR (sf.PermitExpiryDate<GETDATE() AND sf.PermitExpiryDate<@ExpiryDate))
	AND (ISNULL(@ReportTypes,'') = ''
	OR ((CharIndex(',Sanc No,' ,  ',' + @ReportTypes + ',') > 0 AND sf.SancExpiryDate is not null) 
	OR (CharIndex(',Permits,' ,  ',' + @ReportTypes + ',') > 0 AND sf.PermitExpiryDate is not null)
	OR (CharIndex(',Indemnity,' ,  ',' + @ReportTypes + ',') > 0 AND sf.IndemnityNo is not null)))
	AND (ISNULL(@Divisions,'') = '' OR CharIndex(',' + convert(varchar,sf.Departmentid) +',' ,  ',' + @Divisions + ',') > 0)
	AND (@IsAlreadyExpired='false' OR (sf.SancExpiryDate<GETDATE() OR sf.IndemnityExpiryDate<GETDATE() OR sf.PermitExpiryDate<GETDATE()))
END
GO