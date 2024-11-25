SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[DEALList]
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
@SalesRep nvarchar(max)=null,
@LeadForm nvarchar(max) = null,
@Probability nvarchar(max) = null,
@CostProbability nvarchar(max) = null,
@Status nvarchar(max),
@FilterStatus varchar(max) = null,
@EntityContactID int = null,
@DivisionID nvarchar(max) = null,
@DateFrom datetime = null,
@DateTo datetime = null,
@ExpectedCloseDateFrom datetime = null,
@ExpectedCloseDateTo datetime = null,
@IndustryID nvarchar(max) = null,
@TypeID nvarchar(max) = null,
@SubTypeID nvarchar(max) = null,
@ABCID nvarchar(max)  = null,
@isQuotelink bit = null,
@ProductTypeIntID varchar(max) = null,
@ProductIntID varchar(max) = null,
@IsAdmin bit = null,
@UserId int = null,
@RoleId int = null,
@PreSalesRepId nvarchar(max)=null,
@LeadGenerator nvarchar(max)=null,
@TeleSalesRep nvarchar(max)=null,
@ShowWeightedForecast bit = null,
@SalesboardID int = null,
--@TimelineStatus nvarchar(max) = '0',
--@TimelineDateFrom datetime = null,
--@TimelineDateTo datetime = null,
@RejectReasonIDs nvarchar(max)=null,
@DealIDs nvarchar(max)=null,
@ProspectStage nvarchar(max)  = null,
@Text nvarchar(max)  = null,
@CreatedBy nvarchar(max)  = null,
@isJoblink bit = null,
@MachineDetails varchar(max) = null
)
AS
/***************************************************************************
Created by        :    
Created date      :    
Last modified by  :     Bhavesh Dabhi
Last modified     :     2024/08/28
Comments		  :		Corrected Ordering in pagination
***************************************************************************/
SET ARITHABORT ON
if @Start IS NULL Set @Start = 0
if (@Length IS NULL OR @Length = -1) Set @Length = 2147483647
if @SortDir IS NULL Set @SortDir = 'desc'
if @SortColumn IS NULL Set @SortColumn = 0

DECLARE @StartParam BIGINT = @Start
DECLARE @LengthParam BIGINT = @Length
DECLARE @SortColumnParam AS INT = @SortColumn
DECLARE @SortDirParam AS NVARCHAR(10) = @SortDir
DECLARE @LeadIdParam INT = @LeadId
DECLARE @DealIdParam INT = @DealId
DECLARE @RegionParam varchar(max) = @Region
DECLARE @LeadNameParam varchar(max) = @LeadName
DECLARE @AreaCountryParam varchar(max) = @AreaCountry
DECLARE @CompanyParam INT = @Company
DECLARE @CompanyNameParam varchar(max) = @CompanyName
DECLARE @SalesRepParam nvarchar(max)=@SalesRep
DECLARE @LeadFormParam nvarchar(max) = @LeadForm
DECLARE @ProbabilityParam nvarchar(max) = @Probability
DECLARE @CostProbabilityParam nvarchar(max) = @CostProbability
DECLARE @StatusParam nvarchar(max) = @Status
DECLARE @FilterStatusParam varchar(max) = @FilterStatus
DECLARE @EntityContactIDParam int = @EntityContactID
DECLARE @DivisionIDParam nvarchar(max) = @DivisionID
DECLARE @DateFromParam datetime = @DateFrom
DECLARE @DateToParam datetime = @DateTo
DECLARE @ExpectedCloseDateFromParam datetime = @ExpectedCloseDateFrom
DECLARE @ExpectedCloseDateToParam datetime = @ExpectedCloseDateTo
DECLARE @IndustryIDParam nvarchar(max) = @IndustryID
DECLARE @TypeIDParam nvarchar(max) = @TypeID
DECLARE @SubTypeIDParam nvarchar(max) = @SubTypeID
DECLARE @ABCIDParam nvarchar(max)  = @ABCID
DECLARE @isQuotelinkParam bit = @isQuotelink
DECLARE @ProductTypeIntIDParam varchar(max) = @ProductTypeIntID
DECLARE @ProductIntIDParam varchar(max) = @ProductIntID
DECLARE @IsAdminParam bit = @IsAdmin
DECLARE @UserIdParam int = @UserId
DECLARE @RoleIdParam int = @RoleId
DECLARE @PreSalesRepIdParam nvarchar(max)=@PreSalesRepId
DECLARE @LeadGeneratorParam nvarchar(max)=@LeadGenerator
DECLARE @TeleSalesRepParam nvarchar(max)=@TeleSalesRep
DECLARE @ShowWeightedForecastParam bit = @ShowWeightedForecast
DECLARE @SalesboardIDParam int = @SalesboardID
--DECLARE @TimelineStatusParam nvarchar(max) = @TimelineStatus
--DECLARE @TimelineDateFromParam datetime = @TimelineDateFrom
--DECLARE @TimelineDateToParam datetime = @TimelineDateTo
DECLARE @RejectReasonIDsParam nvarchar(max)=@RejectReasonIDs
DECLARE @DealIDsParam nvarchar(max)=@DealIDs
DECLARE @ProspectStageParam nvarchar(max)  = @ProspectStage
DECLARE @CreatedByParam nvarchar(max)  = @CreatedBy
DECLARE @TextParam nvarchar(max)  = @Text
DECLARE @isJoblinkParam bit = @isJoblink

DECLARE @EnableSalesboard varchar(50) = (select TOP 1 SettingValue from SystemSetting where SettingName = 'ENABLE_SALES_BOARD')

BEGIN

if ISNULL(@RoleIdParam,0) = 0 Set @RoleIdParam = (Select UserlevelID From Users Where UserID = @UserIdParam)
if @StartParam IS NULL Set @StartParam = 0

if @Length IS NULL Set @Length = 2147483647 - @StartParam

if @SortDirParam IS NULL Set @SortDirParam = 'desc'

if @SortColumnParam IS NULL Set @SortColumnParam = 0

IF (@IsAdminParam IS NULL)
BEGIN
DECLARE @UserLevel Varchar(500) = (Select UL.Userlevel From USers U Left Join UserLevel UL ON U.UserLevelID = UL.UserLevelID Where U.USerID = @UserIdParam)
SET @IsAdminParam = CASE WHEN @UserLevel LIKE '%Administrator%' THEN 1 ELSE 0 END
END

Declare @DivisionIDs Table
(
  DivisionID int
)

DECLARE @IsSalesManager as bit

set @IsSalesManager = (Select ISNULL(IsSalesManager,0) From Users U Left Join Staff S ON U.StaffID = S.StaffID Where U.UserID = @UserIdParam)

DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'MiDeals')

IF @IsSalesManager = 1 AND ISNULL(@IsAdminParam,0) = 0
BEGIN
	INSERT INTO @DivisionIDs
	select DivisionID from UserDivisions where UserID = @UserIdParam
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

Declare @LeadIDs Table    
(    
  LeadID int    
)   

if(@MachineDetails is not null and @MachineDetails != '')    
Begin    
	Insert into @LeadIDs    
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

Update P
Set Products = L.List,
ProductTypes = A.List
From @ProductLists P
Left Join (Select LeadID, COALESCE(AST.STockDescription+',', '') as List From @Products P Left Join AccStock AST ON P.ProductID = AST.StockID) L
ON P.LeadID = L.LeadID
Left Join (Select LeadID, COALESCE(A.Value+',', '') as List From @ProductTypes P Left Join Lookup A ON P.ProductTypeID = A.LookupID) A
ON P.LeadID = A.LeadID
/*********************************************/

IF @IsAdminParam = 1
BEGIN
select outtbl.* into #tmptbl
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 0 THEN B.LeadID END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 0 THEN B.LeadID END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 1 THEN B.Company END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 1 THEN B.Company END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 2 THEN B.Firstname END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 2 THEN B.Firstname END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 3 THEN B.Surname END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 3 THEN B.Surname END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 4 THEN B.Status END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 4 THEN B.Status END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 5 THEN B.Probability END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 5 THEN B.Probability END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 6 THEN B.Value END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 6 THEN B.Value END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 7 THEN B.Email END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 7 THEN B.Email END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 8 THEN B.Cell END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 8 THEN B.Cell END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 9 THEN B.Tel END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 9 THEN B.Tel END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 10 THEN B.JobTitle END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 10 THEN B.JobTitle END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 11 THEN B.SalesRepname END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 11 THEN B.SalesRepname END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 12 THEN B.LeadFromName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 12 THEN B.LeadFromName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 13 THEN B.IndustryName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 13 THEN B.IndustryName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 14 THEN B.ProductList END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 14 THEN B.ProductList END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 15 THEN B.DateCreated END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 15 THEN B.DateCreated END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 17 THEN B.DocID END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 17 THEN B.DocID END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 18 THEN B.RegionName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 18 THEN B.RegionName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 19 THEN B.EntityType END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 19 THEN B.EntityType END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 20 THEN B.EntitySubType END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 20 THEN B.EntitySubType END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 21 THEN B.LeadName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 21 THEN B.LeadName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 23 THEN B.ExpectedCloseDate END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 23 THEN B.ExpectedCloseDate END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 24 THEN B.Notes END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 24 THEN B.Notes END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 25 THEN B.ProductTypeList END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 25 THEN B.ProductTypeList END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 26 THEN B.Salesboard END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 26 THEN B.Salesboard END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 27 THEN B.Qty END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 27 THEN B.Qty END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 16 OR @SortColumnParam = 22 THEN B.DateCreated END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 16 OR @SortColumnParam = 22 THEN B.DateCreated END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 28 THEN B.PreSalesName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 28 THEN B.PreSalesName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 29 THEN B.TeleSalesName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 29 THEN B.TeleSalesName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 30 THEN B.LeadGeneratorName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 30 THEN B.LeadGeneratorName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 33 THEN B.LeadID END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 33 THEN B.LeadID END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 34 THEN B.ProspectStage END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 34 THEN B.ProspectStage END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 35 THEN B.CreatedByName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 35 THEN B.CreatedByName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 41 THEN B.ContactName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 41 THEN B.ContactName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 43 THEN B.MachineName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 43 THEN B.MachineName END desc,
CASE WHEN @SortDirParam is null AND @SortColumnParam = 0 THEN B.DateCreated END desc
--DateCreated
) AS [Key], *
FROM
(SELECT
LD.LeadID AS LeadID,
EN.Company,
EC.FirstName AS Firstname,
EC.Surname,
LD.DateCreated,
L.Value AS Status,
Probability.Value AS Probability,
ISNULL(LD.Qty,0) as Qty,
LD.InitialAmount AS Value,
EN.EntityID AS EntityID,
EC.EntityContactID AS EntityContactID,
L.LookupID AS StatusID,
Probability.LookupID AS ProbabilityID,
ISNULL(Probability.Colour,'#000000') as ProbabilityColor,
LD.LeadFromID AS LeadFromID,
LF.Value AS LeadFromName,
LD.SalesConsID AS SalesRepID,
LD.SalesTeleID,
LD.SalesPresalesID,
LD.SaleLeadID,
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
EC.IndustryID AS IndustryID,
IND.Value AS IndustryName,
EC.Cell AS Cell,
EC.Phone1 AS Tel,
CONVERT(bit, 'false') AS isExpired,
LD.Sales_Region AS Region,
LD.ProductTypes AS ProductType,
LD.Products AS Products,
REG.Value AS RegionName,
CONVERT(bit,'false') as isNoteCaptured ,
LD.EntityTypeID,
typ.Value as EntityType,
LD.EntitySubTypeID,
styp.Value as EntitySubType,
LD.ABCCatID,
abc.Value as ABC,
CEM.DocID,
CEM.QuoteType,
LD.LeadName,
LD.Notes,
LD.LeadDocument as DealDocument,
--(select top 1 [Date] from LeadStatusLog ls
--where ls.LeadID = LD.LeadID
--order by [Date] desc) as StatusDate,
LDS.[Date] as StatusDate,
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
--(SELECT STUFF
--((SELECT DISTINCT ', ' + pt.Value
--FROM Lookup pt
--WHERE LookupID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
--FROM (SELECT CAST('<M>' + REPLACE(LD.ProductTypes, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
--'NVARCHAR(MAX)'), 1, 2, '')) ProductTypeList,
P.ProductTypes as ProductTypeList,
ISNULL(sb.Value,'') as Salesboard,
LD.SalesboardID,
ISNULL(sb.Colour,'#373b3c') as SalesboardColor,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserIdParam AND StatusID = LD.StatusID AND isListStatus = 1 AND ClassType = 'dealstatus' AND ((@EnableSalesboard = 'FALSE' AND LinkTo IS NULL) OR (@EnableSalesboard = 'TRUE' AND LinkTo = LD.SalesboardID))),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleIdParam AND StatusID = LD.StatusID AND isListStatus = 1 AND ClassType = 'dealstatus' AND ((@EnableSalesboard = 'FALSE' AND LinkTo IS NULL) OR (@EnableSalesboard = 'TRUE' AND LinkTo = LD.SalesboardID))),'#000000')) as StatusColor,
			ISNULL(EA.Address1,'') + ISNULL(', ' + EA.Address2,'') + ISNULL(', ' + EA.City,'') + ISNULL(', ' + EA.Province, '') + ISNULL(', ' + EA.Country,'') as [Address],
LD.Converted as IsConverted,
ps.Value as ProspectStage,
LD.ProspectStageID,
CASE WHEN ISNULL(OVDUE.Overdue,0) = 0 AND ISNULL(FUT.Future,0) = 0 THEN 'Orange'
	WHEN ISNULL(OVDUE.Overdue,0) > 0 AND ISNULL(FUT.Future,0) > 0 THEN 'Purple'
	WHEN ISNULL(OVDUE.Overdue,0) = 0 AND ISNULL(FUT.Future,0) > 0 THEN 'Green'
	WHEN ISNULL(OVDUE.Overdue,0) > 0 AND ISNULL(FUT.Future,0) = 0 THEN 'Red'
	ELSE 'Orange' END as LeadHasActivity,
CB.FirstName + ' ' + CB.Surname as CreatedByName,
CBS.StaffPicture as CreatedByPicture,
EC.FirstName + ' ' + EC.Surname AS ContactName,
machine.MachineConfigID MachineID,
ISNULL(machine.MachineNumber + ' - ','') + machine.MachineDescription as MachineName,
DIV.Value as [Division],
PROJ.ProjectID,
PROJ.ProjectName
FROM LeadDetails AS LD
LEFT JOIN (Select EntityID, Company, Email From Entity) EN ON LD.EntityID = EN.EntityID

-- Kyle 2018.10.12 10:37
-- PLEASE DO NOT CHANGE THIS TO A USERID AS THIS NEEDS TO USE THE STAFFID
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) SALREP ON LD.SalesConsID = SALREP.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) SALREP1 ON SALREP.StaffID = SALREP1.StaffID
	 
LEFT JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) L ON LD.StatusID = L.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) Probability ON LD.ProbabilityID = Probability.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) LF ON LD.LeadFromID = LF.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) IND ON EC.IndustryID = IND.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) REG ON LD.Sales_Region = REG.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) JD ON EC.JobTitle = JD.LookupID
LEFT JOIN (Select EntityID, DocID, PipelineLeadFromID, QuoteType From COST_ESTIMATE_MASTER) CEM ON LD.LeadID = CEM.PipelineLeadFromId
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) typ ON LD.EntityTypeID = typ.LookupID
LEFT JOIN (Select LinkLookupId, Class, VAlue, LinkedTo From LinkLookup) styp ON LD.EntitySubTypeID = styp.LinkLookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) sb ON LD.SalesboardID = sb.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) abc on LD.ABCCatID = abc.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) ps on LD.ProspectStageID = ps.LookupID
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) PRESALE ON LD.SalesPresalesID = PRESALE.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) PRESALE1 ON PRESALE.StaffID = PRESALE1.StaffID
	 
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) TELESALE ON LD.SalesTeleID = TELESALE.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) TELESALE1 ON TELESALE.StaffID = TELESALE1.StaffID
	 
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) LEADGEN ON LD.SaleLeadID = LEADGEN.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) LEADGEN1 ON LEADGEN.StaffID = LEADGEN1.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) CB ON LD.CreatedBy = CB.UserID
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) CBS ON CB.StaffID = CBS.StaffID
LEFT JOIN (Select LeadID,MAX(MachineID) as MachineID From LeadMachine group by LeadID) lm ON LD.LeadID = lm.LeadID
LEFT JOIN (Select MachineConfigID,MachineNumber,MachineDescription From MachineDetails) machine ON lm.MachineID = machine.MachineConfigID
LEFT JOIN (Select EntityID, MAX(Address1) as [Address1], MAX(Address2) as Address2, MAX(City) as City, MAX(Region) as Province, MAX(Country) as Country From EntityAddress Where AddressType LIKE '%Physical%' Group By EntityID) EA
ON LD.EntityID = EA.EntityID
Left Join (Select SUM(OverDue) as OverDue, DealID From (
			Select COUNT(*) as [OverDue], DealID From CallLog Where ISNULL(IsComplete,0) = 0 AND ApptDate <= GetDate() AND (@IsAdmin = 1 OR UserID = @UserId) Group By DealID
			UNION ALL
			Select COUNT(*), DealID From Appointment Where ISNULL(Held,0) = 0 AND [Date] <= GetDate() AND (@IsAdmin = 1 OR ForUserID = @UserID) Group By DealID
			UNION ALL
			Select Count(*), DealID From Activity Where ISNULL(isComplete,0) = 0 AND [DateAction] <= GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By DealID)A
			Group By A.DealID) OVDUE
	ON LD.LEadID = OVDUE.DealID
Left Join (Select SUM(Future) as Future, DealID From (
			Select COUNT(*) as Future, DealID From CallLog Where ISNULL(isComplete,0) = 0 AND Apptdate > GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By DealID
			UNION ALL
			Select COUNT(*) as Future, DealID From Appointment Where ISNULL(Held,0) = 0 AND [Date] > GetDate() AND (@IsAdmin = 1 OR ForUserID = @UserID) Group By DealID
			UNION ALL
			Select COUNT(*) as Future, DealID From Activity Where ISNULL(isComplete,0) = 0 AND [DateAction] > GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By DealID
			)A
			Group By A.DealID) FUT
	ON  LD.LeadID = FUT.DealID
	Left Join @ProductLists P
		ON LD.LeadID = P.LeadID
Left Join (Select LeadID, MAX(Date) as [Date] From LeadStatusLog Group By LeadID) LDS
	ON LD.LeadID = LDS.LeadID
Left Join Lookup DIV
	ON LD.DivisionID = DIV.LookupID
Left Join (Select LeadID, MAX(ProjectID) as [ProjectID] From Projects Where LeadID IS NOT NULL Group By LeadID) MPROJ
	ON LD.LeadID = MPROJ.LeadID
Left Join Projects PROJ
	ON MPROJ.ProjectID = PROJ.ProjectID
WHERE ISNULL(LD.isDeal,0) = 1
AND (ISNULL(@isQuotelinkParam, 0) = 0 OR
(@isQuotelinkParam = 1
AND
(
LD.LeadID = ISNULL(@DealIdParam, 0)
OR
(LD.LeadID NOT IN (SELECT PipelineLeadFromId FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL))
)
))
AND (ISNULL(@isJoblinkParam, 0) = 0 OR
(@isJoblinkParam = 1
AND
(
LD.LeadID = ISNULL(@DealIdParam, 0)
OR
(LD.LeadID NOT IN (SELECT LeadID FROM Projects WHERE LeadID IS NOT NULL and isJob=1))
)
))
AND (@RegionParam ='0' OR CharIndex(','+convert(varchar,LD.Sales_Region)+',',','+@RegionParam+',')>0)
AND (@LeadNameParam IS NULL OR LD.LeadName like '%'+ @LeadNameParam + '%' OR CAST(LD.LeadID as varchar(50)) like '%'+ @LeadNameParam + '%')
AND (@CompanyParam IS NULL OR EN.EntityID = @CompanyParam)
AND (@CompanyNameParam IS NULL OR EN.Company like '%' + @CompanyNameParam + '%' OR EC.Cell like '%' + @CompanyNameParam + '%' OR EC.Phone1 like '%' + @CompanyNameParam + '%' OR (EC.FirstName +' '+EC.Surname) like '%' + @CompanyNameParam + '%' OR EC.Email like '%' + @CompanyNameParam + '%')
AND (@AreaCountryParam IS NULL OR EN.EntityID IN (select EntityID from EntityAddress where Address2 LIKE '%'+@AreaCountryParam+'%' OR  City LIKE '%'+@AreaCountryParam+'%' OR Country LIKE '%'+@AreaCountryParam+'%'))
AND (@SalesRepParam = '0' OR CharIndex(',' + convert(varchar,LD.SalesConsID ) +',' ,  ',' + @SalesRepParam + ',') > 0)
AND (@LeadFormParam ='0' OR CHARINDEX(','+convert(varchar,LD.LeadFromID)+',' , ',' +@LeadFormParam + ',')>0)
AND (@ProbabilityParam = '0' OR CHARINDEX(','+convert(varchar,LD.ProbabilityID)+',',','+@ProbabilityParam+',')>0)
AND (@CostProbabilityParam = '0' OR LD.LeadID IN (select DealID from Deal_CostDetails where CHARINDEX(','+convert(varchar,CostProbabilityID)+',',','+@CostProbabilityParam+',')>0))
AND (@StatusParam ='0' or CHARINDEX(','+ convert(varchar,LD.StatusID)+',',','+@StatusParam+',')>0)
AND (@FilterStatusParam IS NULL OR L.Value = @FilterStatusParam)
AND (@SalesboardIDParam IS NULL OR LD.SalesboardID = @SalesboardIDParam)
AND (@EntityContactIDParam IS NULL OR EC.EntityContactID = @EntityContactIDParam)
AND (@DivisionIDParam='0' or CHARINDEX(','+convert(varchar,LD.DivisionID)+',',','+@DivisionIDParam+',')>0)
AND (@EntityContactIDParam IS NULL OR EC.EntityContactID = @EntityContactIDParam)
AND (@DateFromParam IS NULL OR CAST(LD.DateCreated as DATE) >= CAST(@DateFromParam as DATE))
AND (@DateToParam IS NULL OR CAST(LD.DateCreated as DATE) <= CAST(@DateToParam as DATE))
AND (@ExpectedCloseDateFromParam IS NULL OR CAST(LD.ExpectedCloseDate as DATE) >= CAST(@ExpectedCloseDateFromParam as DATE))
AND (@ExpectedCloseDateToParam IS NULL OR CAST(LD.ExpectedCloseDate as DATE) <= CAST(@ExpectedCloseDateToParam as DATE))
AND (@IndustryIDParam ='0' OR CharIndex(','+convert(varchar,EC.IndustryID)+',',','+@IndustryIDParam+',')>0)
AND (@TypeIDParam='0'OR charIndex(','+convert(varchar,LD.EntityTypeID)+',',','+ @TypeIDParam+',')>0)
AND (@SubTypeIDParam='0' OR charIndex(','+convert(varchar,LD.EntitySubTypeID)+',',','+@SubTypeIDParam+',')>0)
AND (@ABCIDParam ='0' OR CharIndex(','+ convert(varchar,LD.ABCcatid)+',',','+@ABCIDParam+',')>0)
AND (ISNULL(@ProspectStageParam,'0') ='0' OR CharIndex(','+ convert(varchar,LD.ProspectStageID)+',',','+@ProspectStageParam+',')>0)
AND (ISNULL(@CreatedByParam,'0') ='0' OR CharIndex(','+ convert(varchar,LD.CreatedBy)+',',','+@CreatedByParam+',')>0)
AND (@ProductTypeIntIDParam ='0' OR CharIndex(','+convert(varchar,LD.ProductTypes)+',',','+@ProductTypeIntIDParam+',')>0)
AND (@ProductIntIDParam ='0' OR CharIndex(','+ convert(varchar,LD.Products) + ',',','+@ProductIntIDParam+',')>0)
AND (@DealIDsParam IS NULL OR CharIndex(',' + convert(varchar,LD.LeadID ) +',' ,  ',' + @DealIDsParam + ',') > 0)
AND (@PreSalesRepIdParam = '0' OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepIdParam + ',') > 0)
AND (@TeleSalesRepParam = '0' OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRepParam + ',') > 0)
AND (@RejectReasonIDsParam = '0' OR CharIndex(',' + convert(varchar,LD.RejectReasonID ) +',' ,  ',' + @RejectReasonIDsParam + ',') > 0)
AND (@LeadGeneratorParam = '0' OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGeneratorParam + ',') > 0)
AND (@TextParam IS NULL OR LD.LeadName like '%'+ @TextParam + '%' OR CAST(LD.LeadID as varchar(50)) like '%'+ @TextParam + '%'
 OR EN.Company like '%' + @TextParam + '%' OR EC.Cell like '%' + @TextParam + '%' OR EC.Phone1 like '%' + @TextParam + '%' OR (EC.FirstName +' '+EC.Surname) like '%' + @TextParam + '%' OR EC.Email like '%' + @TextParam + '%'
 OR L.Value LIKE '%'+@TextParam+'%' OR LF.Value LIKE '%'+@TextParam+'%' OR PS.Value LIKE '%'+@TextParam+'%' )
 AND (ISNULL(@MachineDetails,'') = '' OR LD.LeadID IN (select LeadID from @LeadIDs))
--AND ((@TimelineStatusParam ='0' AND @TimelineDateFromParam IS NULL AND @TimelineDateToParam IS NULL) OR
--(@TimelineStatusParam !='0' AND @TimelineDateFromParam IS NULL AND @TimelineDateToParam IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatusParam+',')>0)) OR
--(@TimelineStatusParam ='0' AND @TimelineDateFromParam IS NOT NULL AND @TimelineDateToParam IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFromParam as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateToParam as DATE))) OR
--(@TimelineStatusParam !='0' AND @TimelineDateFromParam IS NOT NULL AND @TimelineDateToParam IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFromParam as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateToParam as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatusParam+',')>0))
--)

) B
) outtbl



SELECT C.*,
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = C.LeadID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded
--, dbo.LeadHasActivity(c.LeadID, 1,@UserIdParam,@IsAdminParam) as LeadHasActivity
FROM #tmptbl C
ORDER BY C.[Key]      
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY 

SELECT a.StatusID, a.Status, count(a.StatusID) As STATUS_COUNT,
ISNULL(a.Value,0) as Value,
ISNULL(a.Qty,0) as Qty,
(CASE WHEN @ShowWeightedForecastParam = 1
THEN (CASE WHEN a.Probability IS NOT NULL AND a.Value IS NOT NULL
THEN

(CASE WHEN ISNUMERIC((SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) = 1

THEN
(ISNULL(a.Value,0) *
(SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) / 100
ELSE 0 END)
ELSE 0 END)
ELSE
0
END)
as WeightedForecast,

(CASE WHEN @ShowWeightedForecastParam = 1
THEN (CASE WHEN a.Probability IS NOT NULL AND a.Qty IS NOT NULL
THEN

(CASE WHEN ISNUMERIC((SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) = 1

THEN
(ISNULL(a.Qty,0) *
(SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) / 100
ELSE 0 END)
ELSE 0 END)
ELSE
0
END)
as WeightedQty

FROM #tmptbl a
GROUP BY a.StatusID,a.Value, a.Status,a.Probability,a.Qty
Drop Table #tmptbl
END

IF @IsAdminParam = 0
BEGIN
select outtbl.* into #tmptbl2
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 0 THEN B.LeadID END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 0 THEN B.LeadID END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 1 THEN B.Company END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 1 THEN B.Company END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 2 THEN B.Firstname END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 2 THEN B.Firstname END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 3 THEN B.Surname END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 3 THEN B.Surname END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 4 THEN B.Status END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 4 THEN B.Status END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 5 THEN B.Probability END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 5 THEN B.Probability END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 6 THEN B.Value END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 6 THEN B.Value END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 7 THEN B.Email END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 7 THEN B.Email END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 8 THEN B.Cell END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 8 THEN B.Cell END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 9 THEN B.Tel END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 9 THEN B.Tel END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 10 THEN B.JobTitle END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 10 THEN B.JobTitle END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 11 THEN B.SalesRepname END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 11 THEN B.SalesRepname END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 12 THEN B.LeadFromName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 12 THEN B.LeadFromName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 13 THEN B.IndustryName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 13 THEN B.IndustryName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 14 THEN B.ProductList END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 14 THEN B.ProductList END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 15 THEN B.DateCreated END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 15 THEN B.DateCreated END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 17 THEN B.DocID END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 17 THEN B.DocID END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 18 THEN B.RegionName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 18 THEN B.RegionName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 19 THEN B.EntityType END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 19 THEN B.EntityType END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 20 THEN B.EntitySubType END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 20 THEN B.EntitySubType END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 21 THEN B.LeadName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 21 THEN B.LeadName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 23 THEN B.ExpectedCloseDate END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 23 THEN B.ExpectedCloseDate END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 24 THEN B.Notes END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 24 THEN B.Notes END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 25 THEN B.ProductTypeList END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 25 THEN B.ProductTypeList END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 26 THEN B.Salesboard END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 26 THEN B.Salesboard END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 27 THEN B.Qty END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 27 THEN B.Qty END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 16 OR @SortColumnParam = 22 THEN B.DateCreated END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 16 OR @SortColumnParam = 22 THEN B.DateCreated END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 28 THEN B.PreSalesName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 28 THEN B.PreSalesName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 29 THEN B.TeleSalesName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 29 THEN B.TeleSalesName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 30 THEN B.LeadGeneratorName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 30 THEN B.LeadGeneratorName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 33 THEN B.LeadID END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 33 THEN B.LeadID END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 34 THEN B.ProspectStage END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 34 THEN B.ProspectStage END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 35 THEN B.CreatedByName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 35 THEN B.CreatedByName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 41 THEN B.ContactName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 41 THEN B.ContactName END desc,
CASE WHEN @SortDirParam = 'asc' AND @SortColumnParam = 43 THEN B.MachineName END,
CASE WHEN @SortDirParam = 'desc' AND @SortColumnParam = 43 THEN B.MachineName END desc,
CASE WHEN @SortDirParam is null AND @SortColumnParam = 0 THEN B.DateCreated END desc
--DateCreated
) AS [Key], *
FROM
(SELECT
LD.LeadID AS LeadID,
EN.Company,
EC.FirstName AS Firstname,
EC.Surname,
LD.DateCreated,
L.Value AS Status,
Probability.Value AS Probability,
ISNULL(LD.Qty,0) as Qty,
LD.InitialAmount AS Value,
EN.EntityID AS EntityID,
EC.EntityContactID AS EntityContactID,
L.LookupID AS StatusID,
Probability.LookupID AS ProbabilityID,
ISNULL(Probability.Colour,'#000000') as ProbabilityColor,
LD.LeadFromID AS LeadFromID,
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
EC.IndustryID AS IndustryID,
IND.Value AS IndustryName,
EC.Cell AS Cell,
EC.Phone1 AS Tel,
CONVERT(bit, 'false') AS isExpired,
LD.Sales_Region AS Region,
LD.ProductTypes AS ProductType,
LD.Products AS Products,
REG.Value AS RegionName,
CONVERT(bit,'false') as isNoteCaptured ,
LD.EntityTypeID,
typ.Value as EntityType,
LD.EntitySubTypeID,
styp.Value as EntitySubType,
LD.ABCCatID,
abc.Value as ABC,
CEM.DocID,
CEM.QuoteType,
LD.LeadName,
LD.Notes,
LD.LeadDocument as DealDocument,
--(select top 1 [Date] from LeadStatusLog ls
--where ls.LeadID = LD.LeadID
--order by [Date] desc) as StatusDate,
LDS.[Date] as StatusDate,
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
--(SELECT STUFF
--((SELECT DISTINCT ', ' + pt.Value
--FROM Lookup pt
--WHERE LookupID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
--FROM (SELECT CAST('<M>' + REPLACE(LD.ProductTypes, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
--'NVARCHAR(MAX)'), 1, 2, '')) ProductTypeList,
P.ProductTypes as ProductTypeList,
ISNULL(sb.Value,'') as Salesboard,
LD.SalesboardID,
ISNULL(sb.Colour,'#373b3c') as SalesboardColor,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserIdParam AND StatusID = LD.StatusID AND isListStatus = 1 AND ClassType = 'dealstatus' AND ((@EnableSalesboard = 'FALSE' AND LinkTo IS NULL) OR (@EnableSalesboard = 'TRUE' AND LinkTo = LD.SalesboardID))),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleIdParam AND StatusID = LD.StatusID AND isListStatus = 1 AND ClassType = 'dealstatus' AND ((@EnableSalesboard = 'FALSE' AND LinkTo IS NULL) OR (@EnableSalesboard = 'TRUE' AND LinkTo = LD.SalesboardID))),'#000000')) as StatusColor,
			ISNULL(EA.Address1,'') + ISNULL(', ' + EA.Address2,'') + ISNULL(', ' + EA.City,'') + ISNULL(', ' + EA.Province, '') + ISNULL(', ' + EA.Country,'') as [Address],
LD.Converted as IsConverted,
ps.Value as ProspectStage,
LD.ProspectStageID,
CASE WHEN ISNULL(OVDUE.Overdue,0) = 0 AND ISNULL(FUT.Future,0) = 0 THEN 'Orange'
	WHEN ISNULL(OVDUE.Overdue,0) > 0 AND ISNULL(FUT.Future,0) > 0 THEN 'Purple'
	WHEN ISNULL(OVDUE.Overdue,0) = 0 AND ISNULL(FUT.Future,0) > 0 THEN 'Green'
	WHEN ISNULL(OVDUE.Overdue,0) > 0 AND ISNULL(FUT.Future,0) = 0 THEN 'Red'
	ELSE 'Orange' END as LeadHasActivity,
CB.FirstName + ' ' + CB.Surname as CreatedByName,
CBS.StaffPicture as CreatedByPicture,
EC.FirstName + ' ' + EC.Surname AS ContactName,
ISNULL(machine.MachineNumber + ' - ','') + machine.MachineDescription as MachineName,
DIV.Value as [Division],
PROJ.ProjectID,
PROJ.ProjectName

FROM LeadDetails AS LD
LEFT JOIN (Select EntityID, Company, Email From Entity) EN ON LD.EntityID = EN.EntityID

-- Kyle 2018.10.12 10:37
-- PLEASE DO NOT CHANGE THIS TO A USERID AS THIS NEEDS TO USE THE STAFFID
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) SALREP ON LD.SalesConsID = SALREP.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) SALREP1 ON SALREP.StaffID = SALREP1.StaffID
	 
LEFT JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) L ON LD.StatusID = L.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) Probability ON LD.ProbabilityID = Probability.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) LF ON LD.LeadFromID = LF.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) IND ON EC.IndustryID = IND.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) REG ON LD.Sales_Region = REG.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) JD ON EC.JobTitle = JD.LookupID
LEFT JOIN (Select EntityID, DocID, PipelineLeadFromID, QuoteType From COST_ESTIMATE_MASTER) CEM ON LD.LeadID = CEM.PipelineLeadFromId
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) typ ON LD.EntityTypeID = typ.LookupID
LEFT JOIN (Select LinkLookupId, Class, VAlue, LinkedTo From LinkLookup) styp ON LD.EntitySubTypeID = styp.LinkLookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) sb ON LD.SalesboardID = sb.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) abc on LD.ABCCatID = abc.LookupID
LEFT JOIN (Select LookupID, Class, VAlue, Colour From Lookup) ps on LD.ProspectStageID = ps.LookupID
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) PRESALE ON LD.SalesPresalesID = PRESALE.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) PRESALE1 ON PRESALE.StaffID = PRESALE1.StaffID
	 
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) TELESALE ON LD.SalesTeleID = TELESALE.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) TELESALE1 ON TELESALE.StaffID = TELESALE1.StaffID
	 
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) LEADGEN ON LD.SaleLeadID = LEADGEN.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) LEADGEN1 ON LEADGEN.StaffID = LEADGEN1.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) CB ON LD.CreatedBy = CB.UserID
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) CBS ON CB.StaffID = CBS.StaffID
LEFT JOIN (Select LeadID,MAX(MachineID) as MachineID From LeadMachine group by LeadID) lm ON LD.LeadID = lm.LeadID
LEFT JOIN (Select MachineConfigID,MachineNumber,MachineDescription From MachineDetails) machine ON lm.MachineID = machine.MachineConfigID
LEFT JOIN (Select EntityID, MAX(Address1) as [Address1], MAX(Address2) as Address2, MAX(City) as City, MAX(Region) as Province, MAX(Country) as Country From EntityAddress Where AddressType LIKE '%Physical%' Group By EntityID) EA
ON LD.EntityID = EA.EntityID
Left Join (Select SUM(OverDue) as OverDue, DealID From (
			Select COUNT(*) as [OverDue], DealID From CallLog Where ISNULL(IsComplete,0) = 0 AND ApptDate <= GetDate() AND (@IsAdmin = 1 OR UserID = @UserId) Group By DealID
			UNION ALL
			Select COUNT(*), DealID From Appointment Where ISNULL(Held,0) = 0 AND [Date] <= GetDate() AND (@IsAdmin = 1 OR ForUserID = @UserID) Group By DealID
			UNION ALL
			Select Count(*), DealID From Activity Where ISNULL(isComplete,0) = 0 AND [DateAction] <= GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By DealID)A
			Group By A.DealID) OVDUE
	ON LD.LEadID = OVDUE.DealID
Left Join (Select SUM(Future) as Future, DealID From (
			Select COUNT(*) as Future, DealID From CallLog Where ISNULL(isComplete,0) = 0 AND Apptdate > GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By DealID
			UNION ALL
			Select COUNT(*) as Future, DealID From Appointment Where ISNULL(Held,0) = 0 AND [Date] > GetDate() AND (@IsAdmin = 1 OR ForUserID = @UserID) Group By DealID
			UNION ALL
			Select COUNT(*) as Future, DealID From Activity Where ISNULL(isComplete,0) = 0 AND [DateAction] > GetDate() AND (@IsAdmin = 1 OR UserID = @UserID) Group By DealID
			)A
			Group By A.DealID) FUT
	ON  LD.LeadID = FUT.DealID
	Left Join @ProductLists P
		ON LD.LeadID = P.LeadID
Left Join (Select LeadID, MAX(Date) as [Date] From LeadStatusLog Group By LeadID) LDS
	ON LD.LeadID = LDS.LeadID
Left Join Lookup DIV
	ON LD.DivisionID = DIV.LookupID
Left Join (Select LeadID, MAX(ProjectID) as [ProjectID] From Projects Where LeadID IS NOT NULL Group By LeadID) MPROJ
	ON LD.LeadID = MPROJ.LeadID
Left Join Projects PROJ
	ON MPROJ.ProjectID = PROJ.ProjectID
WHERE ISNULL(LD.isDeal,0) = 1
-- AND (LD.LeadID NOT IN (SELECT PipelineLeadFromId FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL))
AND ((ISNULL(@IsAdminParam, 0) = 1) OR (LD.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserIdParam)))
AND (ISNULL(@isQuotelinkParam, 0) = 0 OR
(@isQuotelinkParam = 1
AND
(
LD.LeadID = ISNULL(@DealIdParam, 0)
OR
(LD.LeadID NOT IN (SELECT PipelineLeadFromId FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL))
)
))
AND (ISNULL(@isJoblinkParam, 0) = 0 OR
(@isJoblinkParam = 1
AND
(
LD.LeadID = ISNULL(@DealIdParam, 0)
OR
(LD.LeadID NOT IN (SELECT LeadID FROM Projects WHERE LeadID IS NOT NULL))
)
))
AND (@RegionParam ='0' OR CharIndex(','+convert(varchar,LD.Sales_Region)+',',','+@RegionParam+',')>0)
AND (@LeadNameParam IS NULL OR LD.LeadName like '%'+ @LeadNameParam + '%' OR CAST(LD.LeadID as varchar(50)) like '%'+ @LeadNameParam + '%')
AND (@CompanyParam IS NULL OR EN.EntityID = @CompanyParam)
AND (@CompanyNameParam IS NULL OR EN.Company like '%' + @CompanyNameParam + '%' OR @CompanyNameParam IS NULL OR EN.Company like '%' + @CompanyNameParam + '%' OR EC.Cell like '%' + @CompanyNameParam + '%' OR EC.Phone1 like '%' + @CompanyNameParam + '%' OR (EC.FirstName +' '+EC.Surname) like '%' + @CompanyNameParam + '%' OR EC.Email like '%' + @CompanyNameParam + '%')
AND (@AreaCountryParam IS NULL OR EN.EntityID IN (select EntityID from EntityAddress where City LIKE '%'+@AreaCountryParam+'%' OR Country LIKE '%'+@AreaCountryParam+'%'))
AND (@SalesRepParam = '0' OR CharIndex(',' + convert(varchar,LD.SalesConsID ) +',' ,  ',' + @SalesRepParam + ',') > 0)
AND (@LeadFormParam ='0' OR CHARINDEX(','+convert(varchar,LD.LeadFromID)+',' , ',' +@LeadFormParam + ',')>0)
AND (@ProbabilityParam = '0' OR CHARINDEX(','+convert(varchar,LD.ProbabilityID)+',',','+@ProbabilityParam+',')>0)
AND (@CostProbabilityParam = '0' OR LD.LeadID IN (select DealID from Deal_CostDetails where CHARINDEX(','+convert(varchar,CostProbabilityID)+',',','+@CostProbabilityParam+',')>0))
AND (@StatusParam ='0' or CHARINDEX(','+ convert(varchar,LD.StatusID)+',',','+@StatusParam+',')>0)
AND (@FilterStatusParam IS NULL OR L.Value = @FilterStatusParam)
AND (@SalesboardIDParam IS NULL OR LD.SalesboardID = @SalesboardIDParam)
AND (@EntityContactIDParam IS NULL OR EC.EntityContactID = @EntityContactIDParam)
AND (@DivisionIDParam='0' or CHARINDEX(','+convert(varchar,LD.DivisionID)+',',','+@DivisionIDParam+',')>0)
AND (@EntityContactIDParam IS NULL OR EC.EntityContactID = @EntityContactIDParam)
AND (@DateFromParam IS NULL OR CAST(LD.DateCreated as DATE) >= CAST(@DateFromParam as DATE))
AND (@DateToParam IS NULL OR CAST(LD.DateCreated as DATE) <= CAST(@DateToParam as DATE))
AND (@ExpectedCloseDateFromParam IS NULL OR CAST(LD.ExpectedCloseDate as DATE) >= CAST(@ExpectedCloseDateFromParam as DATE))
AND (@ExpectedCloseDateToParam IS NULL OR CAST(LD.ExpectedCloseDate as DATE) <= CAST(@ExpectedCloseDateToParam as DATE))
AND (@IndustryIDParam ='0' OR CharIndex(','+convert(varchar,EC.IndustryID)+',',','+@IndustryIDParam+',')>0)
AND (@TypeIDParam='0'OR charIndex(','+convert(varchar,LD.EntityTypeID)+',',','+ @TypeIDParam+',')>0)
AND (@SubTypeIDParam='0' OR charIndex(','+convert(varchar,LD.EntitySubTypeID)+',',','+@SubTypeIDParam+',')>0)
AND (@ABCIDParam ='0' OR CharIndex(','+ convert(varchar,LD.ABCcatid)+',',','+@ABCIDParam+',')>0)
AND (ISNULL(@ProspectStageParam,'0') ='0' OR CharIndex(','+ convert(varchar,LD.ProspectStageID)+',',','+@ProspectStageParam+',')>0)
AND (ISNULL(@CreatedByParam,'0') ='0' OR CharIndex(','+ convert(varchar,LD.CreatedBy)+',',','+@CreatedByParam+',')>0)
AND (@ProductTypeIntIDParam ='0' OR CharIndex(','+convert(varchar,LD.ProductTypes)+',',','+@ProductTypeIntIDParam+',')>0)
AND (@ProductIntIDParam ='0' OR CharIndex(','+ convert(varchar,LD.Products) + ',',','+@ProductIntIDParam+',')>0)
AND (@DealIDsParam IS NULL OR CharIndex(',' + convert(varchar,LD.LeadID ) +',' ,  ',' + @DealIDsParam + ',') > 0)
AND (@PreSalesRepIdParam = '0' OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepIdParam + ',') > 0)
AND (@TeleSalesRepParam = '0' OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRepParam + ',') > 0)
AND (@RejectReasonIDsParam = '0' OR CharIndex(',' + convert(varchar,LD.RejectReasonID ) +',' ,  ',' + @RejectReasonIDsParam + ',') > 0)
AND (@LeadGeneratorParam = '0' OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGeneratorParam + ',') > 0)
AND (@TextParam IS NULL OR LD.LeadName like '%'+ @TextParam + '%' OR CAST(LD.LeadID as varchar(50)) like '%'+ @TextParam + '%'
 OR EN.Company like '%' + @TextParam + '%' OR EC.Cell like '%' + @TextParam + '%' OR EC.Phone1 like '%' + @TextParam + '%' OR (EC.FirstName +' '+EC.Surname) like '%' + @TextParam + '%' OR EC.Email like '%' + @TextParam + '%'
 OR L.Value LIKE '%'+@TextParam+'%' OR LF.Value LIKE '%'+@TextParam+'%' OR PS.Value LIKE '%'+@TextParam+'%' )
  AND (ISNULL(@MachineDetails,'') = '' OR LD.LeadID IN (select LeadID from @LeadIDs))
--AND ((@TimelineStatusParam ='0' AND @TimelineDateFromParam IS NULL AND @TimelineDateToParam IS NULL) OR
--(@TimelineStatusParam !='0' AND @TimelineDateFromParam IS NULL AND @TimelineDateToParam IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatusParam+',')>0)) OR
--(@TimelineStatusParam ='0' AND @TimelineDateFromParam IS NOT NULL AND @TimelineDateToParam IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFromParam as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateToParam as DATE))) OR
--(@TimelineStatusParam !='0' AND @TimelineDateFromParam IS NOT NULL AND @TimelineDateToParam IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFromParam as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateToParam as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatusParam+',')>0))
--)
AND ((@IsSalesManager = 0 AND SALREP1.UserId = @UserIdParam) OR (@IsSalesManager = 1 AND LD.DivisionID IN (select DivisionID from @DivisionIDs)))
) B
) outtbl



SELECT C.*,
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = C.LeadID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded
--, dbo.LeadHasActivity(c.LeadID, 1,@UserIdParam,@IsAdminParam) as LeadHasActivity
FROM #tmptbl2 C
ORDER BY C.[Key]      
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY 

SELECT a.StatusID, a.Status, count(a.StatusID) As STATUS_COUNT,
ISNULL(a.Value,0) as Value,
ISNULL(a.Qty,0) as Qty,
(CASE WHEN @ShowWeightedForecastParam = 1
THEN (CASE WHEN a.Probability IS NOT NULL AND a.Value IS NOT NULL
THEN

(CASE WHEN ISNUMERIC((SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) = 1

THEN
(ISNULL(a.Value,0) *
(SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) / 100
ELSE 0 END)
ELSE 0 END)
ELSE
0
END)
as WeightedForecast,

(CASE WHEN @ShowWeightedForecastParam = 1
THEN (CASE WHEN a.Probability IS NOT NULL AND a.Qty IS NOT NULL
THEN

(CASE WHEN ISNUMERIC((SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) = 1

THEN
(ISNULL(a.Qty,0) *
(SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) / 100
ELSE 0 END)
ELSE 0 END)
ELSE
0
END)
as WeightedQty

FROM #tmptbl2 a
GROUP BY a.StatusID,a.Value, a.Status,a.Probability,a.Qty
Drop Table #tmptbl2
END

--If (OBJECT_ID('tempdb..#tmptbl') Is Not Null)
--Begin
--Drop Table #tmptbl
--End

END

SET ARITHABORT OFF
GO