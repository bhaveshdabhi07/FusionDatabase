SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Global_Online_Search]  
(@SearchString varchar(5000),  
@UserID int,  
@IsAdmin bit,  
@Modules nvarchar(max),  
@DivisionID int,  
@FilterModule nvarchar(max) = null)  
AS  
  
-------------------------------------------------  
----Created By : Freddy Schlechter  
----Created Date : 21/12/2020  
----Modified By : Freddy Schlechter  
----Modified Date : 24/01/2024  
----Comments : Optimized Holding Company Tier Logic  
-------------------------------------------------  
  
  
--DECLARE @SearchString varchar(5000) = '10827'  
--DECLARE @UserID int = 1  
--DECLARE @IsAdmin bit = 1  
--DECLARE @Modules nvarchar(max) = N'CRM,MiLeads,QUOTE,MiActivities,MiDeals,TICKETREPORT,JOBS,STAFF'  
--DECLARE @DivisionID int = 23039  
--DECLARE @FilterModule nvarchar(max) = null  
  
 --@SearchString='10827'  
  
  
DECLARE @UserLevelID int  
set @UserLevelID = (select TOP 1 UserlevelID from Users where UserID = @UserID)  
  
DECLARE @IsCompanySR bit = 0  
DECLARE @IsCompanyDiv bit = 0  
DECLARE @IsContactSR bit = 0  
DECLARE @IsContactDiv bit = 0  
DECLARE @IsQuoteSR bit = 0  
DECLARE @IsQuoteDiv bit = 0  
DECLARE @IsLeadSR bit = 0  
DECLARE @IsLeadDiv bit = 0  
DECLARE @IsDealSR bit = 0  
DECLARE @IsDealDiv bit = 0  
DECLARE @IsJobSR bit = 0  
DECLARE @IsJobDiv bit = 0  
DECLARE @IsActionSR bit = 0  
DECLARE @IsActionDiv bit = 0  
  
DECLARE @Settings nvarchar(max) = (STUFF((SELECT Distinct ',' + SettingName [text()]  
         FROM SystemSetting Where SettingValue = 'TRUE' AND  
SettingName IN ('CRM_COMPANY_DEFAULT_TO_LOGGED_IN','CRM_COMPANY  
_DISABLE_REP_DDL','CRM_COMPANY_DEFAULT_TO_LOGGED_IN_DIVISION','CRM_COMPANY_DISBALE_DIVISION_DDL',  
'CRM_CONTACT_DEFAULT_TO_LOGGED_IN','CRM_CONTACT_DISABLE_REP_DDL','CRM_CONTACT_DEFAULT_TO_LOGGED_IN_DIVISION','CRM_CONTACT_DISBALE_DIVISION_DDL',  
'QUOTE_DEFAULT_TO_LOGGED_IN','QUOTE_DISABLE_REP_DDL','QUOTE_DEFAULT_TO_LOGGED_IN_DIVISION','QUOTE_DISBALE_DIVISION_DDL',  
'LEADS_DEFAULT_TO_LOGGED_IN','LEADS_DISABLE_REP_DDL','LEADS_DEFAULT_TO_LOGGED_IN_DIVISION','LEADS_DISBALE_DIVISION_DDL',  
'DEALS_DEFAULT_TO_LOGGED_IN','DEALS_DISABLE_REP_DDL','DEALS_DEFAULT_TO_LOGGED_IN_DIVISION','DEALS_DISBALE_DIVISION_DDL',  
'JOBS_DEFAULT_TO_LOGGED_IN_TECHNICIAN','JOBS_DISABLE_TECHNICIAN','JOBS_DEFAULT_TO_LOGGED_IN_DIVISION','JOBS_DISABLE_DIVISION',  
'DEFAULT_ACTIVITIY_TO_SALESREP','DISABLE_ACTIVITIY_REP_DDL','DEFAULT_ACTIVITIY_TO_LOGGED_IN_DIVISION','DISBALE_ACTIVITIY_DIVISION_DDL')  
         FOR XML PATH(''), TYPE)  
        .value('.','NVARCHAR(MAX)'),1,1,''))  
  
IF (ISNULL(@IsAdmin,0) = 0)  
BEGIN  
set @IsCompanySR = (CASE WHEN CharIndex(',CRM_COMPANY_DEFAULT_TO_LOGGED_IN,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',CRM_COMPANY_DISABLE_REP_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsCompanyDiv = (CASE WHEN CharIndex(',CRM_COMPANY_DEFAULT_TO_LOGGED_IN_DIVISION,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',CRM_COMPANY_DISBALE_DIVISION_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsContactSR = (CASE WHEN CharIndex(',CRM_CONTACT_DEFAULT_TO_LOGGED_IN,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',CRM_CONTACT_DISABLE_REP_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsContactDiv = (CASE WHEN CharIndex(',CRM_CONTACT_DEFAULT_TO_LOGGED_IN_DIVISION,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',CRM_CONTACT_DISBALE_DIVISION_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsQuoteSR = (CASE WHEN CharIndex(',QUOTE_DEFAULT_TO_LOGGED_IN,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',QUOTE_DISABLE_REP_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsQuoteDiv = (CASE WHEN CharIndex(',QUOTE_DEFAULT_TO_LOGGED_IN_DIVISION,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',QUOTE_DISBALE_DIVISION_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsLeadSR = (CASE WHEN CharIndex(',LEADS_DEFAULT_TO_LOGGED_IN,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',LEADS_DISABLE_REP_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsLeadDiv = (CASE WHEN CharIndex(',LEADS_DEFAULT_TO_LOGGED_IN_DIVISION,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',LEADS_DISBALE_DIVISION_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsDealSR = (CASE WHEN CharIndex(',DEALS_DEFAULT_TO_LOGGED_IN,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',DEALS_DISABLE_REP_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsDealDiv = (CASE WHEN CharIndex(',DEALS_DEFAULT_TO_LOGGED_IN_DIVISION,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',DEALS_DISBALE_DIVISION_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsJobSR = (CASE WHEN CharIndex(',JOBS_DEFAULT_TO_LOGGED_IN_TECHNICIAN,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',JOBS_DISABLE_TECHNICIAN,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsJobDiv = (CASE WHEN CharIndex(',JOBS_DEFAULT_TO_LOGGED_IN_DIVISION,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',JOBS_DISABLE_DIVISION,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsActionSR = (CASE WHEN CharIndex(',DEFAULT_ACTIVITIY_TO_SALESREP,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',DISABLE_ACTIVITIY_REP_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
set @IsActionDiv = (CASE WHEN CharIndex(',DEFAULT_ACTIVITIY_TO_LOGGED_IN_DIVISION,' ,  ',' + @Settings + ',') > 0 AND CharIndex(',DISBALE_ACTIVITIY_DIVISION_DDL,' ,  ',' + @Settings + ',') > 0 THEN 1 ELSE 0 END)  
END  
  
DECLARE @DivTable as TABLE  
(DivisionID int)  
  
IF (@IsAdmin = 1)  
BEGIN  
Insert Into @DivTable (DivisionID)  
(Select LookupID From Lookup where Class = 'Divisions')  
END  
  
IF (ISNULL(@IsAdmin,0) = 0)  
BEGIN  
Insert Into @DivTable (DivisionID)  
(Select Distinct DivisionID From UserDivisions Where UserID = @UserID)  
END  
  
  
/*This handles the Dynamic Holding Company Links*/  
/********************************************/  
DECLARE @EntityList as TABLE  
(  
ID int IDENTITY(1,1),  
[RANK] int,  
EntityID int  
)  
  
Insert Into @EntityList  
Select  
E.[Rank],  
E.EntityID  
From (Select 0 as [Rank], * From Entity) E  
Left Join (Select * From Users U Where U.FirstName LIKE '%' + @SearchString + '%' OR U.Surname LIKE '%' + @SearchString + '%')  U  
ON E.SalesConsID = U.UserID  
Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') OR Address1 LIKE + '%' + @SearchString + '%' OR Address2 LIKE + '%' + @SearchString + '%' Group By EntityID) EA  
ON E.EntityID = EA.EntityID  
Left Join (Select * From EntityContact EC Where EC.FirstName LIKE '%' + @SearchString + '%' OR EC.Surname LIKE '%' + @SearchString + '%' OR ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'') LIKE '%' + @SearchString + '%' OR EC.Phone1 LIKE '%' + @SearchString + '%' OR EC.Cell LIKE '%' + @SearchString + '%' OR EC.Email LIKE '%' + @SearchString + '%') EC  
ON E.EntityID = EC.EntityID  
Left Join (Select * From LeadDetails LD Left Join Lookup L ON LD.StatusID = L.LookupID Where LD.LeadName LIKE '%' + @SearchString + '%' OR L.Value LIKE '%' + @SearchString + '%' OR LD.LeadID LIKE '%' + @SearchString + '%') LD  
ON E.EntityID = LD.EntityID  
Left Join (Select * From Projects P Where P.ProjectID LIKE '%' + @SearchString + '%') P  
ON E.EntityID = P.EntityID  
Left Join (Select * From Tickets T Where T.TicketID LIKE '%' + @SearchString + '%') T  
ON E.EntityID = T.EntityID  
Left Join (Select * From TicketMachine TM Left Join MachineDetails MD ON TM.MachineID = MD.MachineConfigID Where MD.Serialno LIKE '%' + @SearchString +'%' OR MD.MachineNumber LIKE '%' + @SearchString +'%')  TM  
ON TM.TicketID = T.TicketID  
Left Join (Select * From MachineDetails MDD Where MDD.Serialno LIKE '%' + @SearchString +'%' OR MDD.MachineNumber LIKE '%' + @SearchString +'%') MDD  
ON E.EntityId = MDD.EntityID  
Where E.Company LIKE '%' + @SearchString + '%'  
OR E.accountnum LIKE '%' + @SearchString + '%'  
OR E.Switchboard LIKE '%' + @SearchString + '%'  
OR E.Email LIKE '%' + @SearchString + '%'  
OR LD.LeadID LIKE '%' + @SearchString + '%'  
OR LD.LeadName LIKE '%' + @SearchString + '%'  
OR LD.LeadID IS NOT NULL  
  
UNION ALL  
  
Select  
E.[Rank],  
E.AlternateCompanyID  
From (Select 1 as [Rank], * From Entity) E  
Left Join (Select * From Users U Where U.FirstName LIKE '%' + @SearchString + '%' OR U.Surname LIKE '%' + @SearchString + '%')  U  
ON E.SalesConsID = U.UserID  
Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') OR Address1 LIKE + '%' + @SearchString + '%' OR Address2 LIKE + '%' + @SearchString + '%' Group By EntityID) EA  
ON E.EntityID = EA.EntityID  
Left Join (Select * From EntityContact EC Where EC.FirstName LIKE '%' + @SearchString + '%' OR EC.Surname LIKE '%' + @SearchString + '%' OR ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'') LIKE '%' + @SearchString + '%' OR EC.Phone1 LIKE '%' + @SearchString + '%' OR EC.Cell LIKE '%' + @SearchString + '%' OR EC.Email LIKE '%' + @SearchString + '%') EC  
ON E.EntityID = EC.EntityID  
Left Join (Select * From LeadDetails LD Left Join Lookup L ON LD.StatusID = L.LookupID Where LD.LeadName LIKE '%' + @SearchString + '%' OR L.Value LIKE '%' + @SearchString + '%') LD  
ON E.EntityID = LD.EntityID  
Left Join (Select * From Projects P Where P.ProjectID LIKE '%' + @SearchString + '%') P  
ON E.EntityID = P.EntityID  
Left Join (Select * From Tickets T Where T.TicketID LIKE '%' + @SearchString + '%') T  
ON E.EntityID = T.EntityID  
Left Join (Select * From TicketMachine TM Left Join MachineDetails MD ON TM.MachineID = MD.MachineConfigID Where MD.Serialno LIKE '%' + @SearchString +'%' OR MD.MachineNumber LIKE '%' + @SearchString +'%')  TM  
ON TM.TicketID = T.TicketID  
Left Join (Select * From MachineDetails MDD Where MDD.Serialno LIKE '%' + @SearchString +'%' OR MDD.MachineNumber LIKE '%' + @SearchString +'%') MDD  
ON E.EntityId = MDD.EntityID  
Where E.Company LIKE '%' + @SearchString + '%'  
OR E.accountnum LIKE '%' + @SearchString + '%'  
OR E.Switchboard LIKE '%' + @SearchString + '%'  
OR E.Email LIKE '%' + @SearchString + '%'  
  
  
  
UNION ALL  
  
Select  
EA.[Rank],  
EA.AlternateCompanyID  
From (Select 1 as [Rank], * From Entity) E  
Left Join (Select 2 as [Rank], * From Entity) EA  
ON E.AlternateCompanyID = EA.EntityID  
Left Join (Select * From Users U Where U.FirstName LIKE '%' + @SearchString + '%' OR U.Surname LIKE '%' + @SearchString + '%')  U  
ON EA.SalesConsID = U.UserID  
Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') OR Address1 LIKE + '%' + @SearchString + '%' OR Address2 LIKE + '%' + @SearchString + '%' Group By EntityID) EAD  
ON EA.AlternateCompanyID = EAD.EntityID  
Left Join (Select * From EntityContact EC Where EC.FirstName LIKE '%' + @SearchString + '%' OR EC.Surname LIKE '%' + @SearchString + '%' OR ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'') LIKE '%' + @SearchString + '%' OR EC.Phone1 LIKE '%' + @SearchString + '%' OR EC.Cell LIKE '%' + @SearchString + '%' OR EC.Email LIKE '%' + @SearchString + '%') EC  
ON EA.AlternateCompanyID = EC.EntityID  
Left Join (Select * From LeadDetails LD Left Join Lookup L ON LD.StatusID = L.LookupID Where LD.LeadName LIKE '%' + @SearchString + '%' OR L.Value LIKE '%' + @SearchString + '%') LD  
ON EA.AlternateCompanyID = LD.EntityID  
Left Join (Select * From Projects P Where P.ProjectID LIKE '%' + @SearchString + '%') P  
ON EA.AlternateCompanyID = P.EntityID  
Left Join (Select * From Tickets T Where T.TicketID LIKE '%' + @SearchString + '%') T  
ON EA.AlternateCompanyID = T.EntityID  
Left Join (Select * From TicketMachine TM Left Join MachineDetails MD ON TM.MachineID = MD.MachineConfigID Where MD.Serialno LIKE '%' + @SearchString +'%' OR MD.MachineNumber LIKE '%' + @SearchString +'%')  TM  
ON TM.TicketID = T.TicketID  
Left Join (Select * From MachineDetails MDD Where MDD.Serialno LIKE '%' + @SearchString +'%' OR MDD.MachineNumber LIKE '%' + @SearchString +'%') MDD  
ON EA.AlternateCompanyID = MDD.EntityID  
Where E.Company LIKE '%' + @SearchString + '%'  
OR E.accountnum LIKE '%' + @SearchString + '%'  
OR E.Switchboard LIKE '%' + @SearchString + '%'  
OR E.Email LIKE '%' + @SearchString + '%'  
  
  
Insert Into @EntityList  
Select  
EA.[Rank],  
EA.EntityID  
From (Select * From @EntityList Where [RANK] = 2) E  
Left Join (Select 3 as [Rank], * From Entity) EA  
ON E.EntityID = EA.AlternateCompanyID  
  
Insert Into @EntityList  
Select  
EA.[Rank],  
EA.EntityID  
From (Select * From @EntityList Where [RANK] = 3) E  
Left Join (Select 4 as [Rank], * From Entity) EA  
ON E.EntityID = EA.AlternateCompanyID  
  
Insert Into @EntityList  
Select  
EA.[Rank],  
EA.EntityID  
From Entity E  
Left Join (Select 5 as [Rank], * From Entity) EA  
ON E.EntityID = EA.AlternateCompanyID  
Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') OR Address1 LIKE + '%' + @SearchString + '%' OR Address2 LIKE + '%' + @SearchString + '%' Group By EntityID) EAD  
ON EA.EntityID = EAD.EntityID  
Left Join (Select * From Users U Where U.FirstName LIKE '%' + @SearchString + '%' OR U.Surname LIKE '%' + @SearchString + '%')  U  
ON EA.SalesConsID = U.UserID  
Left Join (Select * From EntityContact EC Where EC.FirstName LIKE '%' + @SearchString + '%' OR EC.Surname LIKE '%' + @SearchString + '%' OR ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'') LIKE '%' + @SearchString + '%' OR EC.Phone1 LIKE '%' + @SearchString + '%' OR EC.Cell LIKE '%' + @SearchString + '%' OR EC.Email LIKE '%' + @SearchString + '%') EC  
ON EA.EntityID = EC.EntityID  
Left Join (Select * From LeadDetails LD Left Join Lookup L ON LD.StatusID = L.LookupID Where LD.LeadName LIKE '%' + @SearchString + '%' OR L.Value LIKE '%' + @SearchString + '%') LD  
ON EA.EntityID = LD.EntityID  
Left Join (Select * From Projects P Where P.ProjectID LIKE '%' + @SearchString + '%') P  
ON EA.EntityID = P.EntityID  
Left Join (Select * From Tickets T Where T.TicketID LIKE '%' + @SearchString + '%') T  
ON EA.EntityID = T.EntityID  
Left Join (Select * From TicketMachine TM Left Join MachineDetails MD ON TM.MachineID = MD.MachineConfigID Where MD.Serialno LIKE '%' + @SearchString +'%' OR MD.MachineNumber LIKE '%' + @SearchString +'%')  TM  
ON TM.TicketID = T.TicketID  
Left Join (Select * From MachineDetails MDD Where MDD.Serialno LIKE '%' + @SearchString +'%' OR MDD.MachineNumber LIKE '%' + @SearchString +'%') MDD  
ON EA.EntityId = MDD.EntityID  
Where E.Company LIKE '%' + @SearchString + '%'  
OR E.accountnum LIKE '%' + @SearchString + '%'  
OR E.Switchboard LIKE '%' + @SearchString + '%'  
OR E.Email LIKE '%' + @SearchString + '%'  
  
  
  
Insert Into @EntityList  
Select  
EAA.[Rank],  
EAA.EntityID  
From Entity E  
Left Join (Select 5 as [Rank], * From Entity) EA  
ON E.EntityID = EA.AlternateCompanyID  
Left Join (Select 6 as [Rank], * From Entity) EAA  
ON EA.EntityID = EAA.AlternateCompanyID  
Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') OR Address1 LIKE + '%' + @SearchString + '%' OR Address2 LIKE + '%' + @SearchString + '%' Group By EntityID) EAD  
ON EAD.EntityID = EAA.EntityID  
Left Join (Select * From Users U Where U.FirstName LIKE '%' + @SearchString + '%' OR U.Surname LIKE '%' + @SearchString + '%')  U  
ON EAA.SalesConsID = U.UserID  
Left Join (Select * From EntityContact EC Where EC.FirstName LIKE '%' + @SearchString + '%' OR EC.Surname LIKE '%' + @SearchString + '%' OR ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'') LIKE '%' + @SearchString + '%' OR EC.Phone1 LIKE '%' + @SearchString + '%' OR EC.Cell LIKE '%' + @SearchString + '%' OR EC.Email LIKE '%' + @SearchString + '%') EC  
ON EAA.EntityID = EC.EntityID  
Left Join (Select * From LeadDetails LD Left Join Lookup L ON LD.StatusID = L.LookupID Where LD.LeadName LIKE '%' + @SearchString + '%' OR L.Value LIKE '%' + @SearchString + '%') LD  
ON EAA.EntityID = LD.EntityID  
Left Join (Select * From Projects P Where P.ProjectID LIKE '%' + @SearchString + '%') P  
ON EAA.EntityID = P.EntityID  
Left Join (Select * From Tickets T Where T.TicketID LIKE '%' + @SearchString + '%') T  
ON EAA.EntityID = T.EntityID  
Left Join (Select * From TicketMachine TM Left Join MachineDetails MD ON TM.MachineID = MD.MachineConfigID Where MD.Serialno LIKE '%' + @SearchString +'%' OR MD.MachineNumber LIKE '%' + @SearchString +'%')  TM  
ON TM.TicketID = T.TicketID  
Left Join (Select * From MachineDetails MDD Where MDD.Serialno LIKE '%' + @SearchString +'%' OR MDD.MachineNumber LIKE '%' + @SearchString +'%') MDD  
ON EAA.EntityId = MDD.EntityID  
Where E.Company LIKE '%' + @SearchString + '%'  
OR E.accountnum LIKE '%' + @SearchString + '%'  
OR E.Switchboard LIKE '%' + @SearchString + '%'  
OR E.Email LIKE '%' + @SearchString + '%'  
  
  
;  
WITH CTE AS  
(  
Select  
ID, EntityID, Rank,  
ROW_NUMBER() OVER(PARTITION BY EntityID Order By [Rank],EntityID) as RN  
From @EntityList  
)  
  
Delete EA From CTE  
Left Join @EntityList EA  
ON CTE.ID = EA.ID  
Where CTE.RN > 1  
/********************************************/  
  DECLARE @GlobalOnlineSearch AS TABLE
(
	[Section] varchar(100),
	[ModuleName] varchar(max),
	[Icon] varchar(max),
	[Position] int,
	[RecordID] BIGINT,
	[AccountNum] varchar(max),
	[EntityName] varchar(max),
	[PersonName] varchar(max),
	[ContPic] varchar(max),
	[RecordName] varchar(max),
	[Type] varchar(max),
	[Division] varchar(max),
	[Status] varchar(max),
	[StatusColor] varchar(max),
	[SalesConsultant] varchar(max),
	[SalesConPic] varchar(max),
	[SalesBoard] varchar(max),
	[ParentID] int,
	[EntityID] int,
	[EntityContactID] int,
	[IsHighPriority] bit,
	[Area] nvarchar(max)
)

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='CRM')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area])
		Select  
		'Entity' as [Section],  
		(select top 1 ISNULL(DisplayLabel,Label) from UserModulePermission where PermissionName = 'CRM_Company') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'CRM') as [Icon],  
		(select top 1 Position from UserModulePermission where PermissionName = 'CRM') as Position, 
		ISNULL(E.EntityID,0) as [RecordID],  
		E.accountnum as [AccountNum],  
		E.Company as [EntityName],  
		E.LegalName as [PersonName],  
		null as ContPic,  
		NULL as [RecordName],  
		LT.Value AS [Type],  
		STUFF((SELECT Distinct ',' + L.Value [text()]  
				from EntityDivision ED  
		Join Lookup L  
		ON ED.DivisionID = L.LookupID  
		Where ED.EntityID = E.EntityID AND DivisionID IN  
		(select DivisionID from @DivTable where DivisionID = (CASE WHEN @IsCompanyDiv = 1 THEN @DivisionID ELSE DivisionID END))  
				FOR XML PATH(''), TYPE)  
			.value('.','NVARCHAR(MAX)'),1,1,'') as [Division],  
		LSTAT.Value as [Status],  
		ISNULL(LSTAT.Colour,'#000000') as StatusColor,  
		U.FirstName + ' ' + U.Surname as [SalesConsultant],  
		s.StaffPicture as SalesConPic,  
		NULL as [SalesBoard],  
		NULL as ParentID,  
		E.EntityID,  
		null as EntityContactID,  
		E.IsHighPriority,
		EA.Area
		From @EntityList EL  
		Left Join Entity E  
		ON EL.EntityID = E.EntityId  
		Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2,max(City) as Area From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') Group By EntityID) EA  
		ON E.EntityID = EA.EntityID  
		Left Join Users U  
		ON E.SalesConsID = U.StaffID  
		Left Join Staff s  
		ON U.StaffID = s.StaffID  
		Left Join Lookup LT  
		ON E.EntityTypeID = LT.LookupID  
		Left Join Lookup LSTAT  
		ON E.AccStatID = LSTAT.LookupID  
		Where ISNULL(E.EntityID,0) <> 0  
		AND CharIndex(',CRM,' ,  ',' + @Modules + ',') > 0  
		AND (@IsAdmin = 1 OR (@IsCompanySR = 0 OR (@IsCompanySR = 1 AND U.UserID = @UserID)))  
		AND (@IsAdmin = 1 OR (E.EntityID IN (select EntityID from EntityDivision Where DivisionID IN (select DivisionID from @DivTable where DivisionID = (CASE WHEN @IsCompanyDiv = 1 THEN @DivisionID ELSE DivisionID END)))))  
		AND (@FilterModule IS NULL OR @FilterModule = 'Entity')  
END
  

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='CRM')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area] )
		Select Distinct TOP 15  
		'Entity Contact' as [Section],  
		(select top 1 ISNULL(DisplayLabel,Label) from UserModulePermission where PermissionName = 'CRM_Contact') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'CRM') as [Icon],  
		(select top 1 Position from UserModulePermission where PermissionName = 'CRM_Contact') as Position, 
		ISNULL(EC.EntityContactID,0) as [RecordID],  
		E.accountnum as [AccountNum],  
		E.Company as [EntityName],  
		ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'') as [PersonName],  
		EC.ContactPicture as ContPic,  
		NULL as [RecordName],  
		LT.Value AS [Type],  
		STUFF((SELECT Distinct ',' + L.Value [text()]  
				from EntityContactDivision ED  
		Join Lookup L  
		ON ED.DivisionID = L.LookupID  
		Where ED.EntityContactID = EC.EntityContactID AND DivisionID IN  
		(select DivisionID from @DivTable where DivisionID = (CASE WHEN @IsContactDiv = 1 THEN @DivisionID ELSE DivisionID END))  
				FOR XML PATH(''), TYPE)  
			.value('.','NVARCHAR(MAX)'),1,1,'') as [Division],  
		LSTAT.Value as Status,  
		ISNULL(LSTAT.Colour,'#000000') as StatusColor,  
		U.FirstName + ' ' + U.Surname as [SalesConsultant],  
		s.StaffPicture as SalesConPic,  
		NULL as [SalesBoard],  
		EC.EntityID as ParentID,  
		EC.EntityID,  
		EC.EntityContactID,  
		EC.IsHighPriority,  
		null as Area
		From @EntityList ELL  
		Left Join EntityContact EC  
		ON EC.EntityID = ELL.EntityID  
		LEft Join Entity E  
		ON EC.EntityID = E.EntityID  
		Left Join Users U  
		ON EC.SalesConsID = U.StaffID  
		Left Join Staff s  
		ON U.StaffID = s.StaffID  
		Left Join Lookup LT  
		ON EC.EntityTypeID = LT.LookupID  
		Left Join Lookup LSTAT  
		ON E.AccStatID = LSTAT.LookupID  
		Where ISNULL(E.EntityID,0) <> 0  
		AND CharIndex(',CRM,' ,  ',' + @Modules + ',') > 0  
		AND (@IsAdmin = 1 OR (@IsContactSR = 0 OR (@IsContactSR = 1 AND U.UserID = @UserID)))  
		AND (@IsAdmin = 1 OR (EC.EntityContactID IN (select EntityContactID from EntityContactDivision Where DivisionID IN (select DivisionID from @DivTable where DivisionID = (CASE WHEN @IsContactDiv = 1 THEN @DivisionID ELSE DivisionID END)))))  
		AND (@FilterModule IS NULL OR @FilterModule = 'Entity Contact')  
END

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='MiLeads')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area] )
		Select TOP 15  
		'Lead' as [Section],  
		(select top 1 ISNULL(DisplayLabel,Label) from UserModulePermission where PermissionName = 'MiLeads') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'MiLeads') as [Icon],
		(select top 1 Position from UserModulePermission where PermissionName = 'MiLeads') as Position, 
		ISNULL(LD.LeadID,0) as [RecordID],  
		E.accountnum as [AccountNum],  
		E.Company as [EntityName],  
		EC.FirstName + ' ' + EC.Surname as [PersonName],  
		EC.ContactPicture as ContPic,  
		LD.LeadName as [RecordName],  
		LT.Value AS [Type],  
		LDiv.Value as [Division],  
		L.Value as [Status],  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND ClassType = 'LeadStatus' AND isListStatus = 1 AND StatusID = LD.StatusID),  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND ClassType = 'LeadStatus' AND isListStatus = 1 AND StatusID = LD.StatusID),'#000000')) as StatusColor,  
		U.FirstName + ' ' + U.Surname as [SalesConsultant],  
		s.StaffPicture as SalesConPic,  
		NULL as [SalesBoard],  
		NULL as ParentID,  
		E.EntityID,  
		EC.EntityContactID,  
		null as IsHighPriority,  
		null as Area
		From @EntityList ELL  
		Left Join  LeadDetails LD  
		ON LD.EntityID = ELL.EntityID  
		Left Join Entity E  
		ON ELL.EntityID = E.EntityID  
		Left Join EntityContact EC  
		ON LD.EntityContactID = EC.EntityContactID  
		Left Join Lookup L  
		ON LD.StatusID = L.LookupID  
		Left Join Users U  
		ON LD.SalesConsID = U.StaffID  
		Left Join Staff s  
		ON U.StaffID = s.StaffID  
		Left Join @DivTable D  
		ON LD.DivisionID = D.DivisionID  
		Left Join Lookup LDiv  
		ON LD.DivisionID = LDiv.LookupID  
		Left Join Lookup LT  
		ON LD.EntityTypeID = LT.LookupID  
		Where ISNULL(isDeal,0) = 0  
		AND D.DivisionID IS NOT NULL  
		AND ISNULL(E.EntityId,0) <> 0  
		AND (@IsAdmin = 1 OR (@IsLeadSR = 1 AND U.UserID = @UserID) OR @IsLeadSR = 0)  
		AND (@IsAdmin = 1 OR (@IsLeadDiv = 1 AND D.DivisionID = @DivisionID) OR @IsLeadDiv = 0)  
		AND CharIndex(',MiLeads,' ,  ',' + @Modules + ',') > 0  
		AND (@FilterModule IS NULL OR @FilterModule = 'Lead')  
  
  
END

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='MiDeals')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area] )
		Select TOP 15  
		'Deal' as [Section],  
		(select top 1 ISNULL(DisplayLabel,Label) from UserModulePermission where PermissionName = 'MiDeals') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'MiDeals') as [Icon],  
		(select top 1 Position from UserModulePermission where PermissionName = 'MiDeals') as Position, 
		ISNULL(LD.LeadID,0) as [RecordID],  
		E.accountnum as [AccountNum],  
		E.Company as [EntityName],  
		EC.FirstName + ' ' + EC.Surname as [PersonName],  
		EC.ContactPicture as ContPic,  
		LD.LeadName as [RecordName],  
		LT.Value AS [Type],  
		LDiv.Value as [Division],  
		L.Value as [Status],  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND ClassType = 'DealStatus' AND isListStatus = 1 AND StatusID = LD.StatusID),  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND ClassType = 'DealStatus' AND isListStatus = 1 AND StatusID = LD.StatusID),'#000000')) as StatusColor,  
		U.FirstName + ' ' + U.Surname as [SalesConsultant],  
		s.StaffPicture as SalesConPic,  
		LSB.Value as [SalesBoard],  
		NULL as ParentID,  
		E.EntityID,  
		EC.EntityContactID,  
		null as IsHighPriority,  
		null as Area  
		From @EntityList ELL  
		Left Join LeadDetails LD  
		ON ELL.EntityID = LD.EntityID  
		Left Join Entity E  
		ON E.EntityID = ELL.EntityID  
		Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') Group By EntityID) EA  
		ON E.EntityID = EA.EntityID  
		Left Join EntityContact EC  
		ON LD.EntityContactID = EC.EntityContactID  
		Left Join Lookup L  
		ON LD.StatusID = L.LookupID  
		Left Join Users U  
		ON LD.SalesConsID = U.StaffID  
		Left Join Staff s  
		ON U.StaffID = s.StaffID  
		Left Join @DivTable D  
		ON LD.DivisionID = D.DivisionID  
		Left Join Lookup LDiv  
		ON LD.DivisionID = LDiv.LookupID  
		Left Join Lookup LT  
		ON LD.EntityTypeID = LT.LookupID  
		Left Join Lookup LSB  
		ON LD.SalesboardID = LSB.LookupID  
		Where ISNULL(isDeal,0) = 1  
		AND D.DivisionID IS NOT NULL  
		AND ISNULL(E.EntityId,0) <> 0  
		AND (@IsAdmin = 1 OR (@IsDealSR = 1 AND U.UserID = @UserID) OR @IsDealSR = 0)  
		AND (@IsAdmin = 1 OR (@IsDealDiv = 1 AND D.DivisionID = @DivisionID) OR @IsDealDiv = 0)  
		AND CharIndex(',MiDeals,' ,  ',' + @Modules + ',') > 0  
		AND (@FilterModule IS NULL OR @FilterModule = 'Deal')  
  
END

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='ACTION')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area] )
		Select TOP 15  
		'Action' as [Section],  
		(select top 1 ISNULL(DisplayLabel,Label) from UserModulePermission where PermissionName = 'ACTION') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'ACTION') as [Icon],  
		(select top 1 Position from UserModulePermission where PermissionName = 'ACTION') as Position, 
		ISNULL(A.ActivityID,0) as [RecordID],  
		E.accountnum as [AccountNum],  
		E.Company as [EntityName],  
		EC.FirstName + ' ' + EC.Surname as [PersonName],  
		EC.ContactPicture as ContPic,  
		NULL as [RecordName],  
		LAT.Value AS [Type],  
		LDiv.Value as [Division],  
		LAS.Value as [Status],  
		ISNULL((select TOP 1 Color from ActionStatusMapping where UserID = @UserID AND StatusID = A.ActivityOutcomeID),  
		ISNULL((select TOP 1 Color from ActionStatusMapping where RoleID = @UserLevelID AND StatusID = A.ActivityOutcomeID),'#000000')) as StatusColor,  
		U.FirstName + ' ' + U.Surname as [SalesConsultant],  
		s.StaffPicture as SalesConPic,  
		LAB.Value as [SalesBoard],  
		NULL as ParentID,  
		E.EntityID,  
		EC.EntityContactID,  
		null as IsHighPriority,  
		null as Area  
		From @EntityList ELL  
		Left Join Activity A  
		ON ELL.EntityId = A.EntityID  
		Left Join Entity E  
		ON A.EntityID = E.EntityID  
		Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') Group By EntityID) EA  
		ON E.EntityID = EA.EntityID  
		Left Join EntityContact EC  
		ON A.EntityContactID = EC.EntityContactID  
		Left Join Lookup LAB  
		ON A.ActionSectionID = LAB.LookupID  
		Left Join Lookup LAT  
		ON A.ActivityTypeID = LAT.LookupID  
		Left Join Lookup LAS  
		ON A.ActivityOutcomeID = LAS.LookupID  
		Left Join Users U  
		ON A.UserID = U.UserID  
		Left Join Staff s  
		ON U.StaffID = s.StaffID  
		Left Join @DivTable D  
		ON A.DivID = D.DivisionID  
		Left Join Lookup LDiv  
		ON A.DivID = LDiv.LookupID  
		Where D.DivisionID IS NOT NULL  
		AND ISNULL(E.EntityID,0) <> 0  
		AND (@IsAdmin = 1 OR (@IsActionSR = 1 AND U.UserID = @UserID) OR @IsActionSR = 0)  
		AND (@IsAdmin = 1 OR (@IsActionDiv = 1 AND D.DivisionID = @DivisionID) OR @IsActionSR = 0)  
		AND CharIndex(',MiActivities,' ,  ',' + @Modules + ',') > 0  
		AND (@FilterModule IS NULL OR @FilterModule = 'Action')  
END

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='QUOTE')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area] )
		Select TOP 15  
		'Quote' as [Section],  
		(select top 1 ISNULL(DisplayLabel,Label) from UserModulePermission where PermissionName = 'QUOTE') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'QUOTE') as [Icon],  
		(select top 1 Position from UserModulePermission where PermissionName = 'QUOTE') as Position, 
		ISNULL(CM.DocID,0) as [RecordID],  
		E.accountnum as [AccountNum],  
		E.Company as [EntityName],  
		EC.FirstName + ' ' + EC.Surname as [PersonName],  
		EC.ContactPicture as ContPic,  
		CM.Descr as [RecordName],  
		CASE WHEN ISNULL(CM.QuoteType,0) = 0 THEN 'Quote'  
		WHEN CM.QuoteType = 1 THEN 'B2B'  
		WHEN CM.QuoteType = 2 THEN 'B2C'  
		WHEN CM.QuoteType = 3 THEN 'Roller Blinds' END AS [Type],  
		LDiv.Value as [Division],  
		CM.DocStatus as [Status],  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND ClassType = 'QuoteStatus' AND isListStatus = 1 AND StatusID = st.LookupID),  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND ClassType = 'QuoteStatus' AND isListStatus = 1 AND StatusID = st.LookupID),'#000000')) as StatusColor,  
		U.FirstName + ' ' + U.Surname as [SalesConsultant],  
		s.StaffPicture as SalesConPic,  
		NULL as [SalesBoard],  
		NULL as ParentID,  
		E.EntityID,  
		EC.EntityContactID,  
		null as IsHighPriority,  
		null as Area  
		From @EntityList ELL  
		Left Join COST_ESTIMATE_MASTER CM  
		ON ELL.EntityID = CM.EntityId  
		Left Join Entity E  
		ON CM.EntityID = E.EntityID  
		Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') Group By EntityID) EA  
		ON E.EntityID = EA.EntityID  
		Left Join EntityContact EC  
		ON CM.AttentionOf = EC.EntityContactID  
		Left Join Users U  
		ON CM.SalesRepID = U.UserID  
		Left Join Staff s  
		ON U.StaffID = s.StaffID  
		Left Join Projects P  
		ON CM.ProjectID = P.ProjectID  
		Left Join @DivTable D  
		ON CM.DivisionID = D.DivisionID  
		Left Join Lookup LDiv  
		ON CM.DivisionID = LDiv.LookupID  
		Left Join (select * from Lookup where Class = 'QuoteStatus') st  
		ON CM.DocStatus = st.Value  
		Where D.DivisionID IS NOT NULL  
		AND ISNULL(E.EntityId,0) <> 0  
		AND (@IsAdmin = 1 OR (@IsQuoteSR = 1 AND U.UserID = @UserID) OR @IsQuoteSR = 0)  
		AND (@IsAdmin = 1 OR (@IsQuoteDiv = 1 AND D.DivisionID = @DivisionID) OR @IsQuoteDiv = 0)  
		AND CharIndex(',QUOTE,' ,  ',' + @Modules + ',') > 0  
		AND (@FilterModule IS NULL OR @FilterModule = 'Quote')  
END

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='JOBS')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area] )
		Select TOP 15  
		'Job' as [Section],  
		(select top 1 ISNULL(DisplayLabel,Label) from UserModulePermission where PermissionName = 'JOBS') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'JOBS') as [Icon],  
		(select top 1 Position from UserModulePermission where PermissionName = 'JOBS') as Position, 
		ISNULL(P.ProjectID,0) AS [RecordID],  
		E.accountnum as [AccountNum],  
		E.Company as [EntityName],  
		EC.FirstName + ' ' + EC.Surname as [PersonName],  
		EC.ContactPicture as ContPic,  
		P.ProjectName as [RecordName],  
		LJ.Value AS [Type],  
		LDiv.Value as [Division],  
		LS.Value as [Status],  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND ClassType = 'ProjectState' AND isListStatus = 1 AND StatusID = P.ProjectStateID),  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND ClassType = 'ProjectState' AND isListStatus = 1 AND StatusID = P.ProjectStateID),'#000000')) as StatusColor,  
		U.FirstName + ' ' + U.Surname as [SalesConsultant],  
		s.StaffPicture as SalesConPic,  
		NULL as [SalesBoard],  
		NULL as ParentID,  
		E.EntityID,  
		EC.EntityContactID,  
		null as IsHighPriority,  
		null as Area  
		From Projects P  
		Left Join Entity E  
		ON P.EntityID = E.EntityID  
		Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') Group By EntityID) EA  
		ON E.EntityID = EA.EntityID  
		Left Join (Select ProjectID, MAX(Address1) as Address1, MAX(Address2) as Address2 From JobAddress Where ISNULL(isJobtLocation,0) = 1 AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') Group By ProjectID) PADD  
		ON P.ProjectID = PADD.ProjectID  
		Left Join EntityContact EC  
		ON P.EntityContactID = EC.EntityContactID  
		Left Join Lookup LJ  
		ON P.ProjectTypeID = LJ.LookupID  
		Left Join JobTechnician JT  
		ON P.ProjectID = JT.ProjectID AND JT.IsTechnician=1  
		Left Join Users U  
		ON JT.StaffID = U.StaffID  
		Left Join Staff s  
		ON U.StaffID = s.StaffID  
		Left Join Lookup LS  
		ON P.ProjectStateID = LS.LookupID  
		Left Join @DivTable D  
		ON P.DivID = D.DivisionID  
		Left Join Lookup LDiv  
		ON P.DivID = LDiv.LookupID  
		Where ISNULL(P.IsJob,0) = 1  
		AND D.DivisionID IS NOT NULL  
		AND ISNULL(E.EntityID,0) <> 0  
		AND (@IsAdmin = 1 OR (@IsJobSR = 1 AND U.UserID = @UserID) OR @IsJobSR = 0)  
		AND (@IsAdmin = 1 OR (@IsJobDiv = 1 AND D.DivisionID = @DivisionID) OR @IsJobDiv = 0)  
		AND CharIndex(',JOBS,' ,  ',' + @Modules + ',') > 0  
		AND (@FilterModule IS NULL OR @FilterModule = 'Job')  
END

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='TICKETREPORT')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area])
		Select TOP 15  
		'Ticket' as [Section],  
		(select top 1 ISNULL(DisplayLabel,Label) from UserModulePermission where PermissionName = 'TICKETREPORT') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'TICKETREPORT') as [Icon],  
		(select top 1 Position from UserModulePermission where PermissionName = 'TICKETREPORT') as Position, 
		ISNULL(T.TicketID,0) as [RecordID],  
		E.accountnum as [AccountNum],  
		E.Company as [EntityName],  
		EC.FirstName + ' ' + EC.Surname as [PersonName],  
		EC.ContactPicture as ContPic,  
		T.tSubj as [RecordName],  
		TT.Value AS [Type],  
		LDiv.Value as [Division],  
		TS.Value as [Status],  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND ClassType = 'TicketStatus' AND isListStatus = 1 AND StatusID = T.tStatus),  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND ClassType = 'TicketStatus' AND isListStatus = 1 AND StatusID = T.tStatus),'#000000')) as StatusColor,  
		U.FirstName + ' ' + U.Surname as [SalesConsultant],  
		s.StaffPicture as SalesConPic,  
		NULL as [SalesBoard],  
		NULL as ParentID,  
		E.EntityID,  
		EC.EntityContactID,  
		null as IsHighPriority,  
		null as Area 
		From @EntityList ELL  
		Left Join Tickets T  
		ON ELL.EntityID = T.EntityID  
		Left Join TicketContacts TC  
		ON T.TicketID = TC.TicketID  
		Left Join Entity E  
		ON T.EntityID = E.EntityID  
		Left Join (Select EntityId, MAX(Address1) as Address1, MAX(Address2) as Address2 From EntityAddress Where AddressType LIKE '%Physical%' AND (ISNULL(Address1,'') <> '' OR ISNULL(Address2,'') <> '') Group By EntityID) EA  
		ON E.EntityID = EA.EntityID  
		Left Join EntityContact EC  
		ON TC.EntityContactID = EC.EntityContactID  
		Left Join Users U  
		ON T.UserID = U.UserID  
		Left Join Staff s  
		ON U.StaffID = s.StaffID  
		Left Join Lookup LP  
		ON T.PriorityID = LP.LookupID  
		Left Join Lookup TT  
		ON T.TicketType = TT.LookupID  
		Left Join Lookup TS  
		ON T.tStatus = TS.LookupID  
		Left Join @DivTable D  
		ON T.DivID = D.DivisionID  
		Left Join Lookup LDiv  
		ON T.DivID = LDiv.LookupID  
		Where D.DivisionID IS NOT NULL  
		AND CharIndex(',TICKETREPORT,' ,  ',' + @Modules + ',') > 0  
		AND (@FilterModule IS NULL OR @FilterModule = 'Ticket')  
  
END

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='STAFF')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area])
		Select TOP 15  
		'Staff' as [Section],  
		(select top 1 ISNULL(DisplayLabel,Label) from UserModulePermission where PermissionName = 'STAFF') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'STAFF') as [Icon],  
		(select top 1 Position from UserModulePermission where PermissionName = 'STAFF') as Position, 
		S.STaffID as [RecordID],  
		S.StaffNum as [AccountNum],  
		S.Firstname as [EntityName],  
		S.Firstname + ' ' + S.Surname as [PersonName],  
		S.StaffPicture as ContPic,  
		NULL AS [RecordName],  
		LBus.Value AS [Type],  
		LDiv.Value as [Division],  
		(CASE WHEN S.isActive = 1 THEN 'Active' ELSE 'InActive' END) as [Status],  
		(CASE WHEN S.isActive = 1 THEN '#00FF00' ELSE '#FF0000' END) as [StatusColor],  
		NULL as [SalesConsultant],  
		null as SalesConPic,  
		NULL as [SalesBoard],  
		NULL as ParentID,  
		null as EntityID,  
		null as EntityContactID,  
		null as IsHighPriority,  
		null as Area  
		From Staff S  
		Left Join Lookup LD  
		ON S.Departmentid = LD.LookupID  
		Left Join Lookup BU  
		ON S.JobDepartment = BU.LookupID  
		Left Join @DivTable D  
		ON S.Departmentid = D.DivisionID  
		Left Join Lookup LDiv  
		ON S.DepartmentID = LDiv.LookupID  
		Left Join Lookup LBus  
		ON S.JobDepartment = LBus.LookupID  
		Where (S.Firstname LIKE '%' + @SearchString + '%' OR S.Surname LIKE '%' + @SearchString + '%' OR S.StaffNum LIKE + '%' + @SearchString + '%' OR S.IDNum LIKE '%' + @SearchString + '%'  
		OR S.Email LIKE '%' + @SearchString + '%' OR S.Tel LIKE '%' + @SearchString + '%')  
		AND D.DivisionID IS NOT NULL  
		AND CharIndex(',STAFF,' ,  ',' + @Modules + ',') > 0  
		AND (@FilterModule IS NULL OR @FilterModule = 'Staff')  
  
END

IF((select Value from sublinklookup where class='GlobSearchConfig' and LinkedTo=(Select UserModuleId from  UserModule where ModuleName='MACHINES')) = '1')
BEGIN
		INSERT INTO @GlobalOnlineSearch	 ([Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
		[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
		[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
		[IsHighPriority],[Area])
		Select Top 15  
		'Machines' as [Section],  
		(Select Top 1 ISNULL(DisplayLabel,Label) From UserModulePermission where PermissionName = 'MACHINES') as [ModuleName],  
		(select top 1 IconPath from UserModulePermission where PermissionName = 'MACHINES') as [Icon],  
		(select top 1 Position from UserModulePermission where PermissionName = 'MACHINES') as Position,
		MD.MachineConfigID,  
		E.accountnum as [AccountNum],  
		E.Company as [EntityName],  
		EC.FirstName + ' ' + EC.Surname as [PersonName],  
		EC.ContactPicture as ContPic,  
		MD.Serialno as [RecordName],  
		L.Value as [Type],  
		DIV.Value as [Division],  
		STAT.Value as [Status],  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND ClassType = 'MachineStatus' AND isListStatus = 1 AND StatusID = MD.StatusID),  
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND ClassType = 'MachineStatus' AND isListStatus = 1 AND StatusID = MD.StatusID),'#000000')) as StatusColor,  
		NULL as [SalesConsultant],  
		NULL as SalesConPic,  
		NULL as [SalesBoard],  
		HOL.EntityID as ParentID,  
		E.EntityID,  
		EC.EntityContactID,  
		null as IsHighPriority,  
		null as Area  
		From @EntityList ELL  
		Left Join MachineDetails MD  
		ON ELL.EntityID = MD.EntityID  
		Left Join Entity E  
		ON MD.EntityID = E.EntityID  
		Left Join EntityContact EC  
		ON MD.EntityContactID = EC.EntityContactID  
		Left Join Lookup L  
		ON MD.MachineMakeID = L.LookupID  
		Left Join Lookup DIV  
		ON MD.DivisionID = DIV.LookupID  
		Left Join Lookup STAT  
		ON MD.StatusID = STAT.LookupID  
		Left Join Entity HOL  
		ON E.AlternateCompanyID = HOL.EntityID  
		Left Join LeadContactMapping LCM  
		ON MD.MachineConfigID = LCM.MachineID  
		Left Join EntityContact CML  
		ON LCM.EntityContactID = CML.EntityContactID  
		Where ISNULL(E.EntityId,0) <> 0  
		AND (@FilterModule IS NULL OR @FilterModule = 'Machines')
END

SELECT [Section],[ModuleName],[Icon],[Position],[RecordID],[AccountNum],[EntityName],
[PersonName],[ContPic],[RecordName],[Type],[Division],[Status],[StatusColor],
[SalesConsultant],[SalesConPic],[SalesBoard],[ParentID],[EntityID],[EntityContactID],
[IsHighPriority],[Area] FROM @GlobalOnlineSearch
GO