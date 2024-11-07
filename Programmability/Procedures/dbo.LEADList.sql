SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[LEADList]
(
@Start BIGINT = null,
@Length BIGINT = null,
@SortColumn AS INT = null,
@SortDir AS NVARCHAR(10) = null,
@LeadId INT = null,
@DealId INT = null,
@Region varchar(max) = null,
@LeadName varchar(max) = null,
@AreaCountry varchar(max) = null,
@Company INT = NULL,
@CompanyName varchar(max) = null,
@SalesRep as nvarchar(max) = null,
@LeadForm as nvarchar(max) = null,
@Probability as nvarchar(max)= null,
@Status as nvarchar(max)  = null,
@FilterStatus varchar(max) = null,
@EntityContactID int = null,
@DivisionID nvarchar(max) = null,
@DateFrom datetime = null,
@DateTo datetime = null,
@ExpectedCloseDateFrom datetime = null,
@ExpectedCloseDateTo datetime = null,
@IndustryID nvarchar(max),
@TypeID nvarchar(max),
@SubTypeID nvarchar(max),
@ABCID nvarchar(max),
@isQuotelink bit = null,
@ProductTypeIntID varchar(max) = null,
@ProductIntID varchar(max) = null,
@IsAdmin bit = null,
@UserId int = null,
@Name varchar(max) = null,
@SurName varchar(max) = null,
@CommonSearch varchar(max) = null,
@PreSalesRepId nvarchar(max)=null,
@LeadGenerator nvarchar(max)=null,
@TeleSalesRep nvarchar(max)=null,
--@TimelineStatus nvarchar(max) = '0',
--@TimelineDateFrom datetime = null,
--@TimelineDateTo datetime = null,
@LeadIDs nvarchar(max)=null,
@RejectReasonIDs nvarchar(max)=null,
@CreatedBy nvarchar(max) = '0',
@JobTitle varchar(max) = '0',
@SalesboardID int = null,
@MachineDetails varchar(max) = null
)
AS


/***************************************************************************
Created by			:    
Created date		:    
Last modified by	: Bhavesh Dabhi
Last modified		: 2024/08/14
Comments			: added Machine name in list
***************************************************************************/
--Test Params
--DECLARE @Start BIGINT = 0
--DECLARE @Length BIGINT = 10
--DECLARE @SortColumn AS INT = 0
--DECLARE @SortDir AS NVARCHAR(10) = NULL
--DECLARE @LeadId INT = NULL
--DECLARE @DealId INT = null
--DECLARE @Region varchar(max) =N'0'
--DECLARE @LeadName varchar(max) = NULL
--DECLARE @AreaCountry varchar(max) = NULL
--DECLARE @Company INT = NULL
--DECLARE @CompanyName varchar(max) = NULL
--DECLARE @SalesRep as nvarchar(max) = N'0'
--DECLARE @LeadForm as nvarchar(max) = N'0'
--DECLARE @Probability as nvarchar(max)= N'0'
--DECLARE @Status as nvarchar(max)  = N'0'
--DECLARE @FilterStatus varchar(max) = NULL
--DECLARE @EntityContactID int = NULL
--DECLARE @DivisionID nvarchar(max) = N'0'
--DECLARE @DateFrom datetime = NULL
--DECLARE @DateTo datetime = NULL
--DECLARE @ExpectedCloseDateFrom datetime = NULL
--DECLARE @ExpectedCloseDateTo datetime = NULL
--DECLARE @IndustryID nvarchar(max) = N'0'
--DECLARE @TypeID nvarchar(max) = N'0'
--DECLARE @SubTypeID nvarchar(max) = N'0'
--DECLARE @ABCID nvarchar(max) = N'0'
--DECLARE @isQuotelink bit = NULL
--DECLARE @ProductTypeIntID varchar(max) = N'0'
--DECLARE @ProductIntID varchar(max) = N'0'
--DECLARE @IsAdmin bit = 1
--DECLARE @UserId int = 1
--DECLARE @Name varchar(max) = null
--DECLARE @SurName varchar(max) = null
--DECLARE @CommonSearch varchar(max) = null
--DECLARE @PreSalesRepId nvarchar(max)=N'0'
--DECLARE @LeadGenerator nvarchar(max)=N'0'
--DECLARE @TeleSalesRep nvarchar(max)=N'0'
--DECLARE @RejectReasonIDs nvarchar(max)=N'0'
--DECLARE @CreatedBy nvarchar(max) = N'0'
--DECLARE @JobTitle varchar(max) = N'0'
--DECLARE @LeadIDs nvarchar(max)=null
--DECLARE @SalesboardID int = null
--DECLARE @MachineDetails varchar(max) = null

if @Start IS NULL Set @Start = 0
if (@Length IS NULL OR @Length = -1) Set @Length = 2147483647
if @SortDir IS NULL Set @SortDir = 'desc'
if @SortColumn IS NULL Set @SortColumn = 0

DECLARE @EnableSalesboard varchar(50) = (select TOP 1 SettingValue from SystemSetting where SettingName = 'ENABLE_SALES_BOARD_LEAD')

Declare @DivisionIDs Table
(
	DivisionID int
)

DECLARE @IsSalesManager as bit

set @IsSalesManager = (Select ISNULL(IsSalesManager,0) From Users U Left Join Staff S ON U.StaffID = S.StaffID Where U.UserID = @UserId)

DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'MiLeads')

DECLARE @UserLevel int = (Select U.UserlevelID From USers U Where U.USerID = @UserId)
IF(@IsAdmin IS NULL)
BEGIN
DECLARE @AdminUserLevel int = (Select U.UserlevelID From UserLevel U Where LOWER(U.Userlevel) = 'administrator')

IF(@UserLevel = @AdminUserLevel)
BEGIN
	set @IsAdmin = 1
END
END

IF @IsSalesManager = 1 AND ISNULL(@IsAdmin,0) = 0
BEGIN
	INSERT INTO @DivisionIDs
	select DivisionID from UserDivisions where UserID = @UserId
END

/*********************************************/
--This just handles the Products and Product Type Lists
DECLARE @ProductLists AS TABLE
(
	LeadID int,
	ProductIds varchar(max),
	ProductTypeIDs varchar(max),
	Products varchar(max),
	ProductTypes varchar(max)
)

Insert Into @ProductLists (LeadID, ProductIds, ProductTypeIDs)
Select
	LeadID,
	Products,
	ProductTypes
From LeadDetails
Where (ISNULL(ProductTypes,'') <> '' OR ISNULL(Products,'') <> '')

DECLARE @Products as TABLE
(
	LeadID int,
	ProductID int
)

Insert Into @Products
Select 
	LeadID,
	A.value
From @ProductLists 
CROSS APPLY 
	STRING_SPLIT(ProductIDs, ',') A
Where ISNULL(ProductIDs,'') <> ''

DECLARE @ProductTypes as TABLE
(
	LeadID int,
	ProductTypeID int
)

Insert Into @ProductTypes
Select 
	LeadID,
	A.value
From @ProductLists 
CROSS APPLY 
	STRING_SPLIT(ProductTypeIDs, ',') A
Where ISNULL(ProductTypeIDs,'') <> ''

Declare @DealIDs Table    
(    
  DealID int    
)   

if(@MachineDetails is not null and @MachineDetails != '')    
Begin    
	Insert into @DealIDs    
	select jm.LeadID from LeadMachine jm join MachineDetails md on jm.MachineID = md.MachineConfigID    
	left join LinkLookup ll on md.MachineMakeID = ll.LinkLookupID 
	Left Join Staff sm  
	ON MD.StaffMemberID = sm.StaffID  
	Left Join Staff cu  
	ON MD.CurrentUserID = cu.StaffID  
	Left Join Lookup ws  
	ON MD.WarrentySupplierID = ws.LookupID  
	Left Join Lookup LMD  
	On MD.StatusID = LMD.LookupID  
	Left Join AccStock AST  
	ON MD.StockID = AST.StockID  
	Left Join Lookup ST  
	ON AST.StockType = ST.LookupID  
	Left Join LinkLookup SST  
	ON AST.SubTypeID = SST.LinkLookupID  
	Left Join Lookup MM  
	On MD.MachineMakeID = MM.LookupID
	where (md.MachineDescription LIKE '%'+@MachineDetails+'%' 
	OR ll.Value LIKE '%'+@MachineDetails+'%' 
	OR md.Serialno LIKE '%'+@MachineDetails+'%' 
	OR md.MachineNumber LIKE '%'+@MachineDetails+'%'
	OR MD.Framalink LIKE '%'+@MachineDetails+'%'
	OR AST.StockCode LIKE '%'+@MachineDetails+'%'
	OR AST.StockDescription LIKE '%'+@MachineDetails+'%'
	OR ST.Value LIKE '%'+@MachineDetails+'%'
	OR SST.Value LIKE '%'+@MachineDetails+'%'
	OR MM.Value LIKE '%'+@MachineDetails+'%'
	OR LMD.Value LIKE '%'+@MachineDetails+'%'
	OR ws.Value LIKE '%'+@MachineDetails+'%'
	OR cu.Firstname LIKE '%'+@MachineDetails+'%'
	OR cu.Surname LIKE '%'+@MachineDetails+'%'
	OR sm.Firstname LIKE '%'+@MachineDetails+'%'
	OR sm.Surname LIKE '%'+@MachineDetails+'%'
	OR MD.Licenceno LIKE '%'+@MachineDetails+'%' 
	OR MD.CDNo LIKE '%'+@MachineDetails+'%' 
	OR MD.Notes LIKE '%'+@MachineDetails+'%'  
	OR MD.IPAddress LIKE '%'+@MachineDetails+'%' 
	OR MD.InterfaceScale LIKE '%'+@MachineDetails+'%' 
	OR MD.Options LIKE '%'+@MachineDetails+'%'
	)    
End 

--this is possibly the most cursed TSQL i have yet encountered on this godforsaken plane
Update P
Set 
	Products = (SELECT STUFF(( SELECT ',' + AST.STockDescription
                FROM @Products AP LEFT JOIN AccStock AST ON AP.ProductID = AST.StockID 
				WHERE AP.LeadID = P.leadID
				FOR
                XML PATH('')), 1, 1, '')),
	ProductTypes = (SELECT STUFF(( SELECT ',' + A.Value
                FROM @ProductTypes AP LEFT JOIN Lookup A ON AP.ProductTypeID = A.LookupID
				WHERE AP.LeadID = P.leadID
				FOR
                XML PATH('')), 1, 1, ''))
From @ProductLists P
/*********************************************/

IF @IsAdmin = 1
BEGIN
SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.LeadID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.LeadID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Company END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Company END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Firstname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Firstname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Surname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Surname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Status END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Status END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.Probability END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.Probability END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Value END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Value END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Email END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Email END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Cell END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Cell END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.Tel END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.Tel END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.JobTitle END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.JobTitle END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.SalesRepname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.SalesRepname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.LeadFromName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.LeadFromName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.IndustryName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.IndustryName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ProductList END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ProductList END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.DateCreated END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.RegionName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.RegionName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.LeadName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.LeadName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.ExpectedCloseDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.ExpectedCloseDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 21 THEN B.Notes END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 21 THEN B.Notes END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 23 THEN B.ProductTypeList END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 23 THEN B.ProductTypeList END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 OR @SortColumn = 19 OR @SortColumn = 22 OR @SortColumn = 24 OR @SortColumn = 32 OR @SortColumn = 33 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 OR @SortColumn = 19 OR @SortColumn = 22 OR @SortColumn = 24 OR @SortColumn = 32 OR @SortColumn = 33 THEN B.DateCreated END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 25 THEN B.PreSalesName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 25 THEN B.PreSalesName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 26 THEN B.TeleSalesName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 26 THEN B.TeleSalesName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 27 THEN B.LeadGeneratorName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 27 THEN B.LeadGeneratorName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 28 THEN B.EntityType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 28 THEN B.EntityType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 29 THEN B.EntitySubType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 29 THEN B.EntitySubType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 30 THEN B.LeadID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 30 THEN B.LeadID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 31 THEN B.Firstname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 31 THEN B.Firstname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 34 THEN B.CreatedByName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 34 THEN B.CreatedByName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 38 THEN B.Salesboard END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 38 THEN B.Salesboard END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 40 THEN B.MachineName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 40 THEN B.MachineName END desc,
CASE WHEN @SortDir is null AND @SortColumn = 0 THEN B.DateCreated END desc
--DateCreated
) AS [Key],*
FROM
(
	SELECT
		LD.LeadID AS LeadID,
		EN.Company,
		EC.FirstName AS Firstname,
		EC.Surname,
		EC.ContactPicture,
		LD.DateCreated,
		L.Value AS Status,
		Probability.Value AS Probability,
		ISNULL(Probability.Colour,'#000000') as ProbabilityColor,
		LD.InitialAmount AS Value,
		EN.EntityID AS EntityID,
		EC.EntityContactID AS EntityContactID,
		L.LookupID AS StatusID,
		Probability.LookupID AS ProbabilityID,
		LD.LeadFromID AS LeadFromID,
		LD.LeadDocument,
		LF.Value AS LeadFromName,
		LD.SalesConsID AS SalesRepID,
		SALREP1.FirstName + ' ' + SALREP1.Surname AS SalesRepname,
		SALREP.StaffPicture as SalesRepImage,
		PRESALE1.FirstName + ' ' + PRESALE1.Surname AS PreSalesName,
		PRESALE.StaffPicture as PreSalesImage,
		TELESALE1.FirstName + ' ' + TELESALE1.Surname AS TeleSalesName,
		TELESALE.StaffPicture as TeleSalesImage,
		LEADGEN1.FirstName + ' ' + LEADGEN1.Surname AS LeadGeneratorName,
		LEADGEN.StaffPicture as LeadGeneratorImage,
		EC.JobTitle AS JobTitle,
		JD.Value AS JobTileName,
		EC.Email AS Email,
		LD.DivisionID AS DivisionID,
		LLD.value AS Division,
		EC.IndustryID AS IndustryID,
		IND.Value AS IndustryName,
		EC.Cell AS Cell,
		ISNULL(EC.Phone1, EN.Switchboard) AS Tel,
		CONVERT(bit, 'false') AS isExpired,
		LD.Sales_Region AS Region,
		LD.ProductTypes AS ProductType,
		LD.Products AS Products,
		REG.Value AS RegionName,
		CONVERT(bit,'false') as isNoteCaptured,
		CONVERT(bit,'false') as isContactCaptured,
		LD.EntityTypeID,
		typ.Value as EntityType,
		LD.EntitySubTypeID,
		styp.Value as EntitySubType,
		LD.ABCCatID,
		ABC.Value as [ABC],
		CEM.DocID,
		CEM.QuoteType,
		LD.LeadName,
		TopStatLog.Date as StatusDate,

		--(SELECT STUFF((SELECT DISTINCT ', ' + StockDescription	FROM AccStock WHERE StockID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS FROM (SELECT CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.','NVARCHAR(MAX)'), 1, 2, '')) ProductList,
		P.Products as ProductList,
		LD.ExpectedCloseDate,
		EN.Email as CompanyEmail,
		(',' + ISNULL(LD.ProductTypes,'') + ',') AS ProductTypesAll,
		LD.SalesPresalesID,
		LD.SaleLeadID,
		LD.SalesTeleID,
		LD.Notes,
		--(SELECT STUFF
		--((SELECT DISTINCT ', ' + pt.Value
		--FROM Lookup pt
		--WHERE LookupID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
		--FROM (SELECT CAST('<M>' + REPLACE(LD.ProductTypes, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
		--'NVARCHAR(MAX)'), 1, 2, '')) ProductTypeList,
		P.ProductTypes as ProductTypeList,
		ISNULL(EA.Address1,'') + ISNULL(', ' + EA.Address2,'') + ISNULL(', ' + EA.City,'') + ISNULL(', ' + EA.Province, '') + ISNULL(', ' + EA.Country,'') as [Address],
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserId AND StatusID = LD.StatusID AND isListStatus = 1 AND ClassType = 'leadstatus' AND ((@EnableSalesboard = 'FALSE' AND LinkTo IS NULL) OR (@EnableSalesboard = 'TRUE' AND LinkTo = LD.SalesboardID))),
					ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevel AND StatusID = LD.StatusID AND isListStatus = 1 AND ClassType = 'leadstatus' AND ((@EnableSalesboard = 'FALSE' AND LinkTo IS NULL) OR (@EnableSalesboard = 'TRUE' AND LinkTo = LD.SalesboardID))),'#000000')) as StatusColor,
		CASE WHEN ISNULL(OVDUE.Overdue,0) = 0 AND ISNULL(FUT.Future,0) = 0 THEN 'Orange'
			WHEN ISNULL(OVDUE.Overdue,0) > 0 AND ISNULL(FUT.Future,0) > 0 THEN 'Purple'
			WHEN ISNULL(OVDUE.Overdue,0) = 0 AND ISNULL(FUT.Future,0) > 0 THEN 'Green'
			WHEN ISNULL(OVDUE.Overdue,0) > 0 AND ISNULL(FUT.Future,0) = 0 THEN 'Red'
			ELSE 'Orange' END as LeadHasActivity,
		CB.FirstName + ' ' + CB.Surname as CreatedByName,
		CBS.StaffPicture as CreatedByPicture,
		EN.VATnum as VatNo,
		EAA.AddressType,
		EAA.Address1,
		EAA.Address2,
		EAA.Address3,
		EAA.Address4,
		EAA.City,
		EAA.Code,
		EAA.Country,
		EAA.Province,
		ISNULL(sb.Value,'') as Salesboard,
LD.SalesboardID,
ISNULL(sb.Colour,'#373b3c') as SalesboardColor,
proj.ProjectID,
proj.ProjectName,
machine.MachineConfigID MachineID,
ISNULL(machine.MachineNumber + ' - ','') + machine.MachineDescription as MachineName
	FROM LeadDetails AS LD
	LEFT JOIN (Select EntityID, VATNum, Email, Switchboard, Company From Entity) EN 
		ON LD.EntityID = EN.EntityID
	---- Kyle 2018.10.12 10:39
	---- PLEASE DO NOT CHANGE THIS TO A USERID AS IT NEED TO USE THE STAFFID
	LEFT JOIN (Select StaffID, Firstname, Surname, StaffPicture From Staff) SALREP 
		ON LD.SalesConsID = SALREP.StaffID
	LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) SALREP1 
		ON SALREP.StaffID = SALREP1.StaffID
	LEFT JOIN (Select EntityContactID, Firstname, Surname, EntityId, JobTitle, IndustryID, Email, Cell, Phone1, ContactPicture From EntityContact) EC 
		ON LD.EntityContactID = EC.EntityContactID
	LEFT JOIN (Select LookupID, Class, VAlue From Lookup) L 
		ON LD.StatusID = L.LookupID
	LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) AS Probability 
		ON LD.ProbabilityID = Probability.LookupID
	LEFT JOIN (Select LookupID, Class, VAlue From Lookup) AS LLD 
		ON LD.DivisionID = LLD.LookupID
	LEFT JOIN (Select LookupID, Class, VAlue From Lookup) AS LF 
		ON LD.LeadFromID = LF.LookupID
	LEFT JOIN (Select LookupID, Class, VAlue From Lookup) AS IND 
		ON EC.IndustryID = IND.LookupID
	LEFT JOIN (Select LookupID, Class, VAlue From Lookup) AS REG 
		ON LD.Sales_Region = REG.LookupID
	LEFT JOIN (Select LookupID, Class, VAlue From Lookup) AS JD 
		ON EC.JobTitle = JD.LookupID
	LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) sb ON LD.SalesboardID = sb.LookupID
	LEFT JOIN COST_ESTIMATE_MASTER AS CEM 
		ON LD.LeadID = CEM.PipelineLeadFromId
	LEFT JOIN (Select LookupID, Class, VAlue From Lookup) AS typ 
		ON LD.EntityTypeID = typ.LookupID
	LEFT JOIN LinkLookup AS styp 
		ON LD.EntitySubTypeID = styp.LinkLookupID
	LEFT JOIN (Select LookupID, Class, VAlue From Lookup) ABC 
		ON LD.ABCCatID = ABC.LookupID
	LEFT JOIN (Select StaffID, Firstname, Surname, StaffPicture From Staff) AS PRESALE 
		ON LD.SalesPresalesID = PRESALE.StaffID
	LEFT JOIN Users AS PRESALE1 
		ON PRESALE.StaffID = PRESALE1.StaffID
	LEFT JOIN Projects proj
		ON LD.LeadID = proj.LeadID
	LEFT JOIN (Select StaffID, Firstname, Surname, StaffPicture From Staff) AS TELESALE 
		ON LD.SalesTeleID = TELESALE.StaffID
	LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) AS TELESALE1 
		ON TELESALE.StaffID = TELESALE1.StaffID
	LEFT JOIN (Select StaffID, Firstname, Surname, StaffPicture From Staff) AS LEADGEN 
		ON LD.SaleLeadID = LEADGEN.StaffID
	LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) AS LEADGEN1 
		ON LEADGEN.StaffID = LEADGEN1.StaffID
	LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) AS CB 
		ON LD.CreatedBy = CB.UserID
	LEFT JOIN (Select StaffID, Firstname, Surname, StaffPicture From Staff) AS CBS 
		ON CB.StaffID = CBS.StaffID
	LEFT JOIN (Select LeadID,MAX(MachineID) as MachineID From LeadMachine group by LeadID) lm ON LD.LeadID = lm.LeadID
LEFT JOIN (Select MachineConfigID,MachineNumber,MachineDescription From MachineDetails) machine ON lm.MachineID = machine.MachineConfigID
	LEFT JOIN (Select EntityID, MAX(Address1) as [Address1], MAX(Address2) as Address2, MAX(City) as City, MAX(Region) as Province, MAX(Country) as Country From EntityAddress Where AddressType LIKE '%Physical%' Group By EntityID) EA
		ON LD.EntityID = EA.EntityID
	LEFT JOIN (Select EntityID,MAX(AddressType) as AddressType, MAX(Address1) as [Address1], MAX(Address2) as Address2, MAX(City) as City, MAX(Region) as Province, MAX(Country) as Country, MAX(Code) as Code, MAX(Address3) as Address3, MAX(Address4) as Address4 From EntityAddress Group By EntityID) EAA
		ON LD.EntityID = EAA.EntityID
	Left Join (Select SUM(OverDue) as OverDue, LeadID From (
				Select COUNT(*) as [OverDue], LeadID From CallLog Where ISNULL(IsComplete,0) = 0 AND ApptDate <= GetDate() AND (@IsAdmin = 1 OR UserID = @UserId) Group By LeadID
				UNION ALL
				Select COUNT(*), LeadID From Appointment Where ISNULL(Held,0) = 0 AND [Date] <= GetDate() AND (@IsAdmin = 1 OR ForUserID = @UserID) Group By LeadID
				UNION ALL
				Select Count(*), LeadID From Activity Where ISNULL(isComplete,0) = 0 AND [DateAction] <= GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By LeadID)A
				Group By A.LeadID) OVDUE
		ON LD.LeadID = OVDUE.LeadID
	Left Join (Select SUM(Future) as Future, LeadID From (
				Select COUNT(*) as Future, LeadID From CallLog Where ISNULL(isComplete,0) = 0 AND Apptdate > GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By LeadID
				UNION ALL
				Select COUNT(*) as Future, LeadID From Appointment Where ISNULL(Held,0) = 0 AND [Date] > GetDate() AND (@IsAdmin = 1 OR ForUserID = @UserID) Group By LeadID
				UNION ALL
				Select COUNT(*) as Future, LeadID From Activity Where ISNULL(isComplete,0) = 0 AND [DateAction] > GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By LeadID
				)A
				Group By A.LeadID) FUT
		ON LD.LeadID = FUT.LeadID

	LEFT JOIN (SELECT LEADID,MAX([Date]) as Date FROM LeadStatusLog GROUP BY LeadID) TopStatLog
		ON TopStatLog.LeadID = LD.LeadID
	Left Join @ProductLists P
		ON LD.LeadID = P.LeadID
		
	WHERE
	ISNULL(LD.isDeal,0) = 0
	AND (@CommonSearch IS NULL OR (
	(EN.Company like '%' + @CommonSearch + '%') OR
	(EC.FirstName like '%' + @CommonSearch + '%') OR
	(EC.Surname like '%' + @CommonSearch + '%') OR
	(L.Value like '%' + @CommonSearch + '%')
	))

	AND (ISNULL(@isQuotelink, 0) = 0 OR (@isQuotelink = 1 AND LD.LeadID = ISNULL(@DealId, 0)))
	AND (@Region ='0' OR CharIndex(','+convert(varchar,LD.Sales_Region)+',',',' +@Region+',')>0)
	AND (@JobTitle ='0' OR CharIndex(','+convert(varchar,EC.JobTitle)+',',',' +@JobTitle+',')>0)
	AND (@CreatedBy ='0' OR CharIndex(','+convert(varchar,LD.CreatedBy)+',',',' +@CreatedBy+',')>0)
	AND (@LeadName IS NULL OR LD.LeadName like '%'+ @LeadName + '%' OR CAST(LD.LeadID as varchar(50)) like '%'+ @LeadName + '%')
	AND (@Company IS NULL OR EN.EntityID = @Company)
	AND (@CompanyName IS NULL OR EN.Company like '%' + @CompanyName + '%' OR EC.Cell like '%' + @CompanyName + '%' OR EC.Phone1 like '%' + @CompanyName + '%' OR (EC.Firstname +' '+EC.Surname) like '%' + @CompanyName + '%' OR EC.Email like '%' + @CompanyName + '%')
	AND (@EnableSalesboard = 'FALSE' OR (@EnableSalesboard = 'TRUE' AND (@SalesboardID IS NULL OR LD.SalesboardID = @SalesboardID)))
	AND (@Name IS NULL OR EC.FirstName like '%' + @Name + '%')
	AND (@SurName IS NULL OR EC.Surname like '%' + @SurName + '%')
	AND (@AreaCountry IS NULL OR EN.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))
	AND (@SalesRep = '0' OR CharIndex(',' + convert(varchar,LD.SalesConsID ) +',' ,  ',' + @SalesRep + ',') > 0)
	AND (@LeadForm ='0' OR CHARINDEX(','+convert(varchar,LD.LeadFromID)+',',','+@LeadForm+ ',')>0)
	AND (@Probability ='0' OR CHARINDEX(','+convert(varchar,LD.ProbabilityID)+',',','+@Probability+',')>0)
	AND (@Status ='0' OR CHARINDEX(','+convert(varchar,LD.StatusID)+',',','+@Status+',')>0)
	AND (@FilterStatus IS NULL OR L.Value = @FilterStatus)
	AND (@EntityContactID IS NULL OR EC.EntityContactID = @EntityContactID)
	AND (@DivisionID='0' OR CHARINDEX(',' + convert(varchar,LD.DivisionID)+',',','+@DivisionID+ ',')>0)
	AND (@EntityContactID IS NULL OR EC.EntityContactID = @EntityContactID)
	AND (@DateFrom IS NULL OR CAST(LD.DateCreated as DATE) >= CAST(@DateFrom as DATE))
	AND (@DateTo IS NULL OR CAST(LD.DateCreated as DATE) <= CAST(@DateTo as DATE))
	AND (@ExpectedCloseDateFrom IS NULL OR CAST(LD.ExpectedCloseDate as DATE) >= CAST(@ExpectedCloseDateFrom as DATE))
	AND (@ExpectedCloseDateTo IS NULL OR CAST(LD.ExpectedCloseDate as DATE) <= CAST(@ExpectedCloseDateTo as DATE))

	AND (@IndustryID ='0' OR CHARINDEX(','+CONVERT(varchar,EC.IndustryID)+',',','+@IndustryID+',')>0)
	AND (@TypeID ='0' OR CHARINDEX(','+CONVERT(varchar,LD.EntityTypeID)+',',','+@TypeID+',')>0)
	AND (@SubTypeID ='0' OR CHARINDEX(','+CONVERT(varchar,LD.EntitySubTypeID)+',',','+@SubTypeID+',')>0)
	AND (@ABCID ='0' OR CHARINDEX(','+CONVERT(varchar,LD.ABCCatID)+',',','+@ABCID+',')>0)
	AND (@ProductTypeIntID = '0' OR (',' + isnull(LD.ProductTypes,'') + ',') like '%' + isnull(@ProductTypeIntID,'') + '%')
	AND (@ProductIntID ='0' OR (',' + isnull(LD.Products,'') + ',') like '%' + isnull(@ProductIntID,'') + '%')

	AND (@PreSalesRepId = '0' OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepId + ',') > 0)
	AND (@TeleSalesRep = '0' OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRep + ',') > 0)
	AND (@LeadGenerator = '0' OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGenerator + ',') > 0)
	AND (@LeadIDs IS NULL OR CharIndex(',' + convert(varchar,LD.LeadID ) +',' ,  ',' + @LeadIDs + ',') > 0)
	AND (@RejectReasonIDs = '0' OR CharIndex(',' + convert(varchar,LD.RejectReasonID ) +',' ,  ',' + @RejectReasonIDs + ',') > 0)
	AND (ISNULL(@MachineDetails,'') = '' OR LD.LeadID IN (select DealID from @DealIDs))
	--AND (
	--(@TimelineStatus ='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR
	--(@TimelineStatus !='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0)) OR
	--(@TimelineStatus ='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE))) OR
	--(@TimelineStatus !='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0))
	--)

) B
) outtbl

SELECT C.*,
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = C.LeadID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded
--,LeadHasActivity(c.LeadID, 0,@UserId,@IsAdmin) as LeadHasActivity
FROM #tmptbl C
ORDER BY C.[Key]      
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY 

SELECT a.StatusID, a.Status, count(a.StatusID) As STATUS_COUNT
FROM #tmptbl a
GROUP BY a.StatusID, a.Status
--DROP TABLE #tmptbl
END

IF @IsAdmin = 0
BEGIN
SELECT outtbl.* into #tmptbl2
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.LeadID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.LeadID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Company END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Company END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Firstname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Firstname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Surname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Surname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Status END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Status END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.Probability END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.Probability END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Value END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Value END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Email END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Email END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Cell END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Cell END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.Tel END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.Tel END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.JobTitle END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.JobTitle END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.SalesRepname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.SalesRepname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.LeadFromName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.LeadFromName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.IndustryName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.IndustryName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ProductList END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ProductList END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.DateCreated END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.RegionName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.RegionName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.LeadName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.LeadName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.ExpectedCloseDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.ExpectedCloseDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 21 THEN B.Notes END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 21 THEN B.Notes END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 23 THEN B.ProductTypeList END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 23 THEN B.ProductTypeList END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 OR @SortColumn = 19 OR @SortColumn = 22 OR @SortColumn = 24 OR @SortColumn = 32 OR @SortColumn = 33 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 OR @SortColumn = 19 OR @SortColumn = 22 OR @SortColumn = 24 OR @SortColumn = 32 OR @SortColumn = 33 THEN B.DateCreated END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 25 THEN B.PreSalesName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 25 THEN B.PreSalesName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 26 THEN B.TeleSalesName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 26 THEN B.TeleSalesName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 27 THEN B.LeadGeneratorName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 27 THEN B.LeadGeneratorName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 28 THEN B.EntityType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 28 THEN B.EntityType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 29 THEN B.EntitySubType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 29 THEN B.EntitySubType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 30 THEN B.LeadID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 30 THEN B.LeadID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 31 THEN B.Firstname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 31 THEN B.Firstname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 34 THEN B.CreatedByName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 34 THEN B.CreatedByName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 38 THEN B.Salesboard END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 38 THEN B.Salesboard END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 40 THEN B.MachineName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 40 THEN B.MachineName END desc,
CASE WHEN @SortDir is null AND @SortColumn = 0 THEN B.DateCreated END desc
--DateCreated
) AS [Key],*
FROM
(
SELECT
	LD.LeadID AS LeadID,
	EN.Company,
	EC.FirstName AS Firstname,
	EC.Surname,
	EC.ContactPicture,
	LD.DateCreated,
	L.Value AS Status,
	Probability.Value AS Probability,
	ISNULL(Probability.Colour,'#000000') as ProbabilityColor,
	LD.InitialAmount AS Value,
	EN.EntityID AS EntityID,
	EC.EntityContactID AS EntityContactID,
	L.LookupID AS StatusID,
	Probability.LookupID AS ProbabilityID,
	LD.LeadFromID AS LeadFromID,
	LD.LeadDocument,
	LF.Value AS LeadFromName,
	LD.SalesConsID AS SalesRepID,
	SALREP1.FirstName + ' ' + SALREP1.Surname AS SalesRepname,
	SALREP.StaffPicture as SalesRepImage,
	PRESALE1.FirstName + ' ' + PRESALE1.Surname AS PreSalesName,
	PRESALE.StaffPicture as PreSalesImage,
	TELESALE1.FirstName + ' ' + TELESALE1.Surname AS TeleSalesName,
	TELESALE.StaffPicture as TeleSalesImage,
	LEADGEN1.FirstName + ' ' + LEADGEN1.Surname AS LeadGeneratorName,
	LEADGEN.StaffPicture as LeadGeneratorImage,
	EC.JobTitle AS JobTitle,
	JD.Value AS JobTileName,
	EC.Email AS Email,
	LD.DivisionID AS DivisionID,
	LLD.Value AS Division,
	EC.IndustryID AS IndustryID,
	IND.Value AS IndustryName,
	EC.Cell AS Cell,
	ISNULL(EC.Phone1, EN.Switchboard) AS Tel,
	CONVERT(bit, 'false') AS isExpired,
	LD.Sales_Region AS Region,
	LD.ProductTypes AS ProductType,
	LD.Products AS Products,
	REG.Value AS RegionName,
	CONVERT(bit,'false') as isNoteCaptured ,
	CONVERT(bit,'false') as isContactCaptured,
	LD.EntityTypeID,
	typ.Value as EntityType,
	LD.EntitySubTypeID,
	styp.Value as EntitySubType,
	LD.ABCCatID,
	ABC.Value as ABC,
	CEM.DocID,
	CEM.QuoteType,
	LD.LeadName,
	TopStatLog.Date as StatusDate,
	--(SELECT STUFF
	--((SELECT DISTINCT ', ' + StockDescription
	--FROM AccStock
	--WHERE StockID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
	--FROM (SELECT CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
	--'NVARCHAR(MAX)'), 1, 2, '')) ProductList,
	P.Products as ProductList,
	LD.ExpectedCloseDate,
	EN.Email as CompanyEmail,
	(',' + ISNULL(LD.ProductTypes,'') + ',') AS ProductTypesAll,
	LD.SalesPresalesID,
	LD.SaleLeadID,
	LD.SalesTeleID,
	LD.Notes,
	--(SELECT STUFF
	--((SELECT DISTINCT ', ' + pt.Value
	--FROM Lookup pt
	--WHERE LookupID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
	--FROM (SELECT CAST('<M>' + REPLACE(LD.ProductTypes, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
	--'NVARCHAR(MAX)'), 1, 2, '')) ProductTypeList,
	P.ProductTypes as ProductTypeList,
	ISNULL(EA.Address1,'') + ISNULL(', ' + EA.Address2,'') + ISNULL(', ' + EA.City,'') + ISNULL(', ' + EA.Province, '') + ISNULL(', ' + EA.Country,'') as [Address],
	ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserId AND StatusID = LD.StatusID AND isListStatus = 1 AND ClassType = 'leadstatus' AND ((@EnableSalesboard = 'FALSE' AND LinkTo IS NULL) OR (@EnableSalesboard = 'TRUE' AND LinkTo = LD.SalesboardID))),
				ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevel AND StatusID = LD.StatusID AND isListStatus = 1 AND ClassType = 'leadstatus' AND ((@EnableSalesboard = 'FALSE' AND LinkTo IS NULL) OR (@EnableSalesboard = 'TRUE' AND LinkTo = LD.SalesboardID))),'#000000')) as StatusColor,
	CASE WHEN ISNULL(OVDUE.Overdue,0) = 0 AND ISNULL(FUT.Future,0) = 0 THEN 'Orange'
		WHEN ISNULL(OVDUE.Overdue,0) > 0 AND ISNULL(FUT.Future,0) > 0 THEN 'Purple'
		WHEN ISNULL(OVDUE.Overdue,0) = 0 AND ISNULL(FUT.Future,0) > 0 THEN 'Green'
		WHEN ISNULL(OVDUE.Overdue,0) > 0 AND ISNULL(FUT.Future,0) = 0 THEN 'Red'
		ELSE 'Orange' END as LeadHasActivity,
	CB.FirstName + ' ' + CB.Surname as CreatedByName,
	CBS.StaffPicture as CreatedByPicture,
	ISNULL(sb.Value,'') as Salesboard,
LD.SalesboardID,
ISNULL(sb.Colour,'#373b3c') as SalesboardColor,
proj.ProjectID,
proj.ProjectName,
ISNULL(machine.MachineNumber + ' - ','') + machine.MachineDescription as MachineName
FROM LeadDetails AS LD
LEFT OUTER JOIN Entity AS EN 
	ON LD.EntityID = EN.EntityID
-- Kyle 2018.10.12 10:39
-- PLEASE DO NOT CHANGE THIS TO A USERID AS IT NEED TO USE THE STAFFID
LEFT JOIN Staff AS SALREP 
	ON LD.SalesConsID = SALREP.StaffID
LEFT JOIN Users AS SALREP1 
	ON SALREP.StaffID = SALREP1.StaffID
LEFT JOIN EntityContact AS EC 
	ON LD.EntityContactID = EC.EntityContactID
LEFT JOIN (Select LookupID, Class, VAlue From Lookup) AS LLD 
	ON LD.DivisionID = LLD.LookupID
LEFT JOIN Lookup AS L 
	ON LD.StatusID = L.LookupID
LEFT JOIN Lookup AS Probability 
	ON LD.ProbabilityID = Probability.LookupID
LEFT JOIN Lookup AS LF 
	ON LD.LeadFromID = LF.LookupID
LEFT JOIN Lookup AS IND 
	ON EC.IndustryID = IND.LookupID
LEFT JOIN Lookup AS REG 
	ON LD.Sales_Region = REG.LookupID
LEFT JOIN Lookup AS JD 
	ON EC.JobTitle = JD.LookupID
LEFT JOIN COST_ESTIMATE_MASTER AS CEM 
	ON LD.LeadID = CEM.PipelineLeadFromId
LEFT JOIN Lookup AS typ 
	ON LD.EntityTypeID = typ.LookupID
LEFT JOIN Projects proj
		ON LD.LeadID = proj.LeadID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) sb ON LD.SalesboardID = sb.LookupID
LEFT JOIN LinkLookup AS styp 
	ON LD.EntitySubTypeID = styp.LinkLookupID
LEFT JOIN Lookup ABC 
	ON LD.ABCCatID = ABC.LookupID
LEFT OUTER JOIN Staff AS PRESALE 
	ON LD.SalesPresalesID = PRESALE.StaffID
LEFT OUTER JOIN Users AS PRESALE1 
	ON PRESALE.StaffID = PRESALE1.StaffID
LEFT OUTER JOIN Staff AS TELESALE 
	ON LD.SalesTeleID = TELESALE.StaffID
LEFT OUTER JOIN Users AS TELESALE1 
	ON TELESALE.StaffID = TELESALE1.StaffID
LEFT OUTER JOIN Staff AS LEADGEN 
	ON LD.SaleLeadID = LEADGEN.StaffID
LEFT OUTER JOIN Users AS LEADGEN1 
	ON LEADGEN.StaffID = LEADGEN1.StaffID
LEFT OUTER JOIN Users AS CB 
	ON LD.CreatedBy = CB.UserID
LEFT OUTER JOIN Staff AS CBS 
	ON CB.StaffID = CBS.StaffID
LEFT JOIN (Select LeadID,MAX(MachineID) as MachineID From LeadMachine group by LeadID) lm ON LD.LeadID = lm.LeadID
LEFT JOIN (Select MachineConfigID,MachineNumber,MachineDescription From MachineDetails) machine ON lm.MachineID = machine.MachineConfigID
LEFT JOIN (Select EntityID, MAX(Address1) as [Address1], MAX(Address2) as Address2, MAX(City) as City, MAX(Region) as Province, MAX(Country) as Country From EntityAddress Where AddressType LIKE '%Physical%' Group By EntityID) EA
	ON LD.EntityID = EA.EntityID
Left Join (Select SUM(OverDue) as OverDue, LeadID From (
			Select COUNT(*) as [OverDue], LeadID From CallLog Where ISNULL(IsComplete,0) = 0 AND ApptDate <= GetDate() AND (@IsAdmin = 1 OR UserID = @UserId) Group By LeadID
			UNION ALL
			Select COUNT(*), LeadID From Appointment Where ISNULL(Held,0) = 0 AND [Date] <= GetDate() AND (@IsAdmin = 1 OR ForUserID = @UserID) Group By LeadID
			UNION ALL
			Select Count(*), LeadID From Activity Where ISNULL(isComplete,0) = 0 AND [DateAction] <= GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By LeadID)A
			Group By A.LeadID) OVDUE
	ON LD.LeadID = OVDUE.LeadID
Left Join (Select SUM(Future) as Future, LeadID From (
			Select COUNT(*) as Future, LeadID From CallLog Where ISNULL(isComplete,0) = 0 AND Apptdate > GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By LeadID
			UNION ALL
			Select COUNT(*) as Future, LeadID From Appointment Where ISNULL(Held,0) = 0 AND [Date] > GetDate() AND (@IsAdmin = 1 OR ForUserID = @UserID) Group By LeadID
			UNION ALL
			Select COUNT(*) as Future, LeadID From Activity Where ISNULL(isComplete,0) = 0 AND [DateAction] > GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By LeadID
			)A
			Group By A.LeadID) FUT
	ON LD.LeadID = FUT.LeadID
LEFT JOIN (SELECT LEADID,MAX([Date]) as Date FROM LeadStatusLog GROUP BY LeadID) TopStatLog
	ON TopStatLog.LeadID = LD.LeadID
Left Join @ProductLists P
	ON LD.LeadID = P.LeadID
WHERE
ISNULL(LD.isDeal,0) = 0
AND (@CommonSearch IS NULL OR (
(EN.Company like '%' + @CommonSearch + '%') OR
(EC.FirstName like '%' + @CommonSearch + '%') OR
(EC.Surname like '%' + @CommonSearch + '%') OR
(L.Value like '%' + @CommonSearch + '%')
))

AND (ISNULL(@isQuotelink, 0) = 0 OR (@isQuotelink = 1 AND LD.LeadID = ISNULL(@DealId, 0)))
AND (@Region ='0' OR CharIndex(','+convert(varchar,LD.Sales_Region)+',',',' +@Region+',')>0)
AND (@JobTitle ='0' OR CharIndex(','+convert(varchar,EC.JobTitle)+',',',' +@JobTitle+',')>0)
AND (@CreatedBy = '0' OR CharIndex(','+convert(varchar,LD.CreatedBy)+',',',' +@CreatedBy+',')>0)
AND (@LeadName IS NULL OR LD.LeadName like '%'+ @LeadName + '%' OR CAST(LD.LeadID as varchar(50)) like '%'+ @LeadName + '%')
AND (@Company IS NULL OR EN.EntityID = @Company)
AND (@CompanyName IS NULL OR EN.Company like '%' + @CompanyName + '%' OR EC.Cell like '%' + @CompanyName + '%' OR EC.Phone1 like '%' + @CompanyName + '%' OR (EC.Firstname +' '+EC.Surname) like '%' + @CompanyName + '%' OR EC.Email like '%' + @CompanyName + '%')
AND (@EnableSalesboard = 'FALSE' OR (@EnableSalesboard = 'TRUE' AND (@SalesboardID IS NULL OR LD.SalesboardID = @SalesboardID)))
AND (@Name IS NULL OR EC.FirstName like '%' + @Name + '%')
AND (@SurName IS NULL OR EC.Surname like '%' + @SurName + '%')
AND (@AreaCountry IS NULL OR EN.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))
AND (@SalesRep = '0' OR CharIndex(',' + convert(varchar,LD.SalesConsID ) +',' ,  ',' + @SalesRep + ',') > 0)
AND (@LeadForm ='0' OR CHARINDEX(','+convert(varchar,LD.LeadFromID)+',',','+@LeadForm+ ',')>0)
AND (@Probability ='0' OR CHARINDEX(','+convert(varchar,LD.ProbabilityID)+',',','+@Probability+',')>0)
AND (@Status ='0' OR CHARINDEX(','+convert(varchar,LD.StatusID)+',',','+@Status+',')>0)
AND (@FilterStatus IS NULL OR L.Value = @FilterStatus)
AND (@EntityContactID IS NULL OR EC.EntityContactID = @EntityContactID)
AND (@DivisionID='0' OR CHARINDEX(',' + convert(varchar,LD.DivisionID)+',',','+@DivisionID+ ',')>0)
AND (@EntityContactID IS NULL OR EC.EntityContactID = @EntityContactID)
AND (@DateFrom IS NULL OR CAST(LD.DateCreated as DATE) >= CAST(@DateFrom as DATE))
AND (@DateTo IS NULL OR CAST(LD.DateCreated as DATE) <= CAST(@DateTo as DATE))
AND (@ExpectedCloseDateFrom IS NULL OR CAST(LD.ExpectedCloseDate as DATE) >= CAST(@ExpectedCloseDateFrom as DATE))
AND (@ExpectedCloseDateTo IS NULL OR CAST(LD.ExpectedCloseDate as DATE) <= CAST(@ExpectedCloseDateTo as DATE))

AND (@IndustryID ='0' OR CHARINDEX(','+CONVERT(varchar,EC.IndustryID)+',',','+@IndustryID+',')>0)
AND (@TypeID ='0' OR CHARINDEX(','+CONVERT(varchar,LD.EntityTypeID)+',',','+@TypeID+',')>0)
AND (@SubTypeID ='0' OR CHARINDEX(','+CONVERT(varchar,LD.EntitySubTypeID)+',',','+@SubTypeID+',')>0)
AND (@ABCID ='0' OR CHARINDEX(','+CONVERT(varchar,LD.ABCCatID)+',',','+@ABCID+',')>0)
AND (@ProductTypeIntID = '0' OR (',' + isnull(LD.ProductTypes,'') + ',') like '%' + isnull(@ProductTypeIntID,'') + '%')
AND (@ProductIntID ='0' OR (',' + isnull(LD.Products,'') + ',') like '%' + isnull(@ProductIntID,'') + '%')

AND (@PreSalesRepId = '0' OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepId + ',') > 0)
AND (@TeleSalesRep = '0' OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRep + ',') > 0)
AND (@LeadGenerator = '0' OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGenerator + ',') > 0)
AND (@LeadIDs IS NULL OR CharIndex(',' + convert(varchar,LD.LeadID ) +',' ,  ',' + @LeadIDs + ',') > 0)
AND (@RejectReasonIDs = '0' OR CharIndex(',' + convert(varchar,LD.RejectReasonID ) +',' ,  ',' + @RejectReasonIDs + ',') > 0)
AND (ISNULL(@MachineDetails,'') = '' OR LD.LeadID IN (select DealID from @DealIDs))
--AND ((@TimelineStatus ='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR
--(@TimelineStatus !='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0)) OR
--(@TimelineStatus ='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE))) OR
--(@TimelineStatus !='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0))
--)
AND ((@IsSalesManager = 0 AND SALREP1.UserId = @UserId) OR (@IsSalesManager = 1 AND LD.DivisionID IN (select DivisionID from @DivisionIDs)))
) B
) outtbl


SELECT C.*,
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = C.LeadID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded
--, LeadHasActivity(c.LeadID, 0,@UserId,@IsAdmin) as LeadHasActivity
FROM #tmptbl2 C
ORDER BY C.[Key]      
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY 

SELECT a.StatusID, a.Status, count(a.StatusID) As STATUS_COUNT
FROM #tmptbl2 a
GROUP BY a.StatusID, a.Status
DROP TABLE #tmptbl2

END
GO