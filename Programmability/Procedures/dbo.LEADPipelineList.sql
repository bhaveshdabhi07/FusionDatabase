SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[LEADPipelineList]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@CompanyName varchar(max) = null,
@SalesRepIDs varchar(max) = null,
@LeadFromIDs varchar(max) = null,
@ProbabilityIDs varchar(max) = null,
@Status int  = null,
@Year int  = null,
@DivisionIDs varchar(max) = null,
@DateFrom datetime = null,

@DateTo datetime = null,
@ExpectedCloseDateFrom datetime = null,
@ExpectedCloseDateTo datetime = null,
@IsAdmin bit = null,
@UserId int = null,
@isSalesForcast bit = null,
@PreSalesRepId nvarchar(max)=null,
@LeadGenerator nvarchar(max)=null,
@TeleSalesRep nvarchar(max)=null,
@AreaCountry nvarchar(max) = null,
@ABCList nvarchar(max)=null,
@Dealname nvarchar(max)=null,
@IndustryList nvarchar(max)=null,
@ProductOfInterestList StringArray readonly,
@ProductTypeOfInterest StringArray readonly,
@RegionList nvarchar(max)=null,
@StatusList nvarchar(max)=null,
@TypeList nvarchar(max)=null,
@SubTypeList nvarchar(max)=null,
@SalesboardID int = null,
@MachineDetails nvarchar(max) = null
--@TimelineStatus nvarchar(max) = null,
--@TimelineDateFrom datetime = null,
--@TimelineDateTo datetime = null
)
AS
/***************************************************************************
Created by        :     Bhavesh	Dabhi
Created date      :		13/03/2019
Last modified by  :     Himanshu Sharma
Last modified     :     2024/08/20
Comments		  :		Added New Fields
***************************************************************************/
SET ARITHABORT ON

BEGIN

DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'MiLeads')

DECLARE @IsSalesManager as bit

set @IsSalesManager = (Select ISNULL(IsSalesManager,0) From Users U Left Join Staff S ON U.StaffID = S.StaffID Where U.UserID = @UserId)

DECLARE @productofinterestcount int = (select count([value]) from @ProductOfInterestList);
DECLARE @producttypeofinterestcount int = (select count([value]) from @ProductTypeOfInterest);

DECLARE @DisqStatus INT
set @DisqStatus = (select LookupID from Lookup where Class = 'leadstatus' AND Value = 'DISQUALIFIED' AND ((@SalesboardID IS NULL AND LookupID NOT IN (select DISTINCT StatusID from SalesBoardStatusLink where [Type] = 'Lead')) OR (@SalesboardID IS NOT NULL AND LookupID IN (select DISTINCT StatusID from SalesBoardStatusLink where [Type] = 'Lead' AND SalesboardID = @SalesboardID))))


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


SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @Order = 0 THEN ISNULL(X.StatusDate,X.LeadID) END desc,
CASE WHEN @Order = 1 AND @Column = 'company' THEN X.Company END,
CASE WHEN @Order = 2 AND @Column = 'company' THEN X.Company END desc,
CASE WHEN @Order = 1 AND @Column = 'username' THEN X.Firstname END,
CASE WHEN @Order = 2 AND @Column = 'username' THEN X.Firstname END desc,
CASE WHEN @Order = 1 AND @Column = 'probability' THEN X.Probability END,
CASE WHEN @Order = 2 AND @Column = 'probability' THEN X.Probability END desc,
CASE WHEN @Order = 1 AND @Column = 'value' THEN X.Value END,
CASE WHEN @Order = 2 AND @Column = 'value' THEN X.Value END desc,
CASE WHEN @Order = 1 AND @Column = 'industry' THEN X.IndustryName END,
CASE WHEN @Order = 2 AND @Column = 'industry' THEN X.IndustryName END desc,
CASE WHEN @Order = 1 AND @Column = 'salesconsultant' THEN X.SalesRepname END,
CASE WHEN @Order = 2 AND @Column = 'salesconsultant' THEN X.SalesRepname END desc,
CASE WHEN @Order = 1 AND @Column = 'products' THEN X.ProductList END,
CASE WHEN @Order = 2 AND @Column = 'products' THEN X.ProductList END desc,
CASE WHEN @Order = 1 AND @Column = 'datecreated' THEN X.DateCreated END,
CASE WHEN @Order = 2 AND @Column = 'datecreated' THEN X.DateCreated END desc,
CASE WHEN @Order = 1 AND @Column = 'notes' THEN X.Notes END,
CASE WHEN @Order = 2 AND @Column = 'notes' THEN X.Notes END desc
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
LD.InitialAmount AS Value,
EN.EntityID AS EntityID,
EC.EntityContactID AS EntityContactID,
LD.StatusID,
Probability.LookupID AS ProbabilityID,
LD.LeadFromID AS LeadFromID,
LF.Value AS LeadFromName,
LD.SalesConsID AS SalesRepID,
SALREP.StaffPicture as SalesRepImage,
EC.Email AS Email,
LD.DivisionID AS DivisionID,
EC.Cell,
EC.Phone1 As Tel,
JOB.Value As JobTileName,
DIV.Value As Division,
EC.Region As RegionName,
SB.Value As Salesboard,
typ.Value As EntityType,
styp.Value As EntitySubType,
ABC.Value As ABCCat,
P.ProjectName,
machine.MachineDescription As MachineName,
TELESALE1.FirstName + ' ' + TELESALE1.Surname AS TeleSalesName,
PRESALE1.FirstName + ' ' + PRESALE1.Surname AS PreSalesName,
SALREP1.FirstName + ' ' + SALREP1.Surname AS SalesRepname,
LEADGEN1.FirstName + ' ' + LEADGEN1.Surname AS LeadGeneratorName,
EC.IndustryID AS IndustryID,
IND.Value AS IndustryName,
CONVERT(bit, 'false') AS isExpired,
LD.ProductTypes AS ProductType,
LD.Products AS Products,
LD.LeadName,
LD.Notes,
(SELECT STUFF
((SELECT DISTINCT ', ' + StockDescription
FROM AccStock
WHERE StockID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
FROM (SELECT CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
'NVARCHAR(MAX)'), 1, 2, '')) ProductList,
LD.ExpectedCloseDate,
(select TOP 1 Date from LeadStatusLog where LeadID = LD.LeadID order by Date desc) as StatusDate,
EN.Email as CompanyEmail
FROM dbo.LeadDetails AS LD
LEFT OUTER JOIN dbo.Entity AS EN ON LD.EntityID = EN.EntityID

-- Kyle 2018.10.12 10:39
-- PLEASE DO NOT CHANGE THIS TO A USERID AS IT NEED TO USE THE STAFFID
LEFT OUTER JOIN dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID
LEFT OUTER JOIN dbo.Users AS SALREP1 ON SALREP.StaffID = SALREP1.StaffID

LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS L ON LD.StatusID = L.LookupID
LEFT OUTER JOIN dbo.Lookup AS Probability ON LD.ProbabilityID = Probability.LookupID
LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
LEFT OUTER JOIN dbo.Lookup AS IND ON EC.IndustryID = IND.LookupID
LEFT OUTER JOIN dbo.Lookup AS DIV ON LD.DivisionID = DIV.LookupID
LEFT OUTER JOIN dbo.Lookup AS SB ON LD.SalesboardID = SB.LookupID
LEFT OUTER JOIN dbo.Lookup AS JOB ON EC.JobTitle = JOB.LookupID
LEFT OUTER JOIN dbo.Lookup AS LG ON EN.SalesSolutionID = LG.LookupID
LEFT JOIN (Select LookupID, Class, VAlue From Lookup) AS typ ON LD.EntityTypeID = typ.LookupID
LEFT JOIN LinkLookup AS styp ON LD.EntitySubTypeID = styp.LinkLookupID
LEFT OUTER JOIN dbo.Projects AS P ON LD.LeadID = P.LeadID
LEFT JOIN (Select LookupID, Class, VAlue From Lookup) ABC ON LD.ABCCatID = ABC.LookupID
LEFT JOIN (Select LeadID,MAX(MachineID) as MachineID From LeadMachine group by LeadID) lm ON LD.LeadID = lm.LeadID
LEFT JOIN (Select MachineConfigID,MachineNumber,MachineDescription From MachineDetails) machine ON lm.MachineID = machine.MachineConfigID
LEFT JOIN (Select StaffID, Firstname, Surname, StaffPicture From Staff) AS PRESALE ON LD.SalesPresalesID = PRESALE.StaffID
LEFT JOIN Users AS PRESALE1 ON PRESALE.StaffID = PRESALE1.StaffID
LEFT JOIN (Select StaffID, Firstname, Surname, StaffPicture From Staff) AS TELESALE ON LD.SalesTeleID = TELESALE.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) AS TELESALE1 ON TELESALE.StaffID = TELESALE1.StaffID
LEFT JOIN (Select StaffID, Firstname, Surname, StaffPicture From Staff) AS LEADGEN ON LD.SaleLeadID = LEADGEN.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) AS LEADGEN1 ON LEADGEN.StaffID = LEADGEN1.StaffID

WHERE
ISNULL(LD.isDeal,0) = 0
-- AND LD.LeadID NOT IN (SELECT PipelineLeadFromId FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL)
AND ((ISNULL(@IsAdmin, 0) = 1) OR ((@IsSalesManager = 1 AND LD.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserId)) OR 
(@IsSalesManager = 0 AND SALREP1.UserID = @UserId)))
AND (@CompanyName IS NULL OR EN.Company like '%' + @CompanyName + '%' OR EC.Cell like '%' + @CompanyName + '%' OR EC.Phone1 like '%' + @CompanyName + '%' OR (EC.FirstName +' '+EC.Surname) like '%' + @CompanyName + '%' OR EC.Email like '%' + @CompanyName + '%')
AND (@SalesRepIDs IS NULL OR CharIndex(',' + convert(varchar, LD.SalesConsID) +',' ,  ',' + @SalesRepIDs + ',') > 0)
AND (@ProbabilityIDs IS NULL OR CharIndex(',' + convert(varchar, LD.ProbabilityID) +',' ,  ',' + @ProbabilityIDs + ',') > 0) 
AND (@LeadFromIDs IS NULL OR CharIndex(',' + convert(varchar, LD.LeadFromID) +',' ,  ',' + @LeadFromIDs + ',') > 0) 
AND (@DivisionIDs IS NULL OR CharIndex(',' + convert(varchar, LD.DivisionID) +',' ,  ',' + @DivisionIDs + ',') > 0) 
AND ((@isSalesForcast = 1 AND ((@Status IS NULL AND LD.ExpectedCloseDate is NULL) OR (Month(LD.ExpectedCloseDate) = @Status AND Year(LD.ExpectedCloseDate) = @Year)) AND LD.StatusID != @DisqStatus)
OR (@isSalesForcast = 0 AND (@Status IS NULL OR LD.StatusID = @Status)))
AND (@DateFrom IS NULL OR CAST(LD.DateCreated as DATE) >= CAST(@DateFrom as DATE))
AND (@DateTo IS NULL OR CAST(LD.DateCreated as DATE) <= CAST(@DateTo as DATE))
AND (@ExpectedCloseDateFrom IS NULL OR CAST(LD.ExpectedCloseDate as DATE) >= CAST(@ExpectedCloseDateFrom as DATE))
AND (@ExpectedCloseDateTo IS NULL OR CAST(LD.ExpectedCloseDate as DATE) <= CAST(@ExpectedCloseDateTo as DATE))
AND (@SalesboardID IS NULL OR LD.SalesboardID = @SalesboardID)
AND (@PreSalesRepId IS NULL OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepId + ',') > 0) 
AND (@TeleSalesRep IS NULL OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRep + ',') > 0) 
AND (@LeadGenerator IS NULL OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGenerator + ',') > 0) 
AND (@AreaCountry IS NULL OR LD.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))
AND (@Dealname IS NULL OR LD.LeadName like '%'+ @Dealname + '%')
AND (@RegionList IS NULL OR CharIndex(','+convert(varchar,LD.Sales_Region)+',',','+@RegionList+',')>0)
AND (@IndustryList  IS NULL OR CharIndex(','+convert(varchar,EC.IndustryID)+',',','+@IndustryList+',')>0)
AND (@TypeList IS NULL OR charIndex(','+convert(varchar,LD.EntityTypeID)+',',','+ @TypeList+',')>0)
AND (@SubTypeList IS NULL OR charIndex(','+convert(varchar,LD.EntitySubTypeID)+',',','+@SubTypeList+',')>0)
AND (@ABCList IS NULL OR CharIndex(','+ convert(varchar,LD.ABCcatid)+',',','+@ABCList+',')>0)
AND (ISNULL(@MachineDetails,'') = '' OR LD.LeadID IN (select LeadID from @LeadIDs))
--AND ((@TimelineStatus IS NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR
--(@TimelineStatus IS NOT NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0)) OR
--(@TimelineStatus IS NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE))) OR
--(@TimelineStatus IS NOT NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0))
--)

AND (@productofinterestcount = 0 OR (
 EXISTS 
    ( 
        SELECT * 
        FROM @ProductOfInterestList AS i 
        WHERE CharIndex(','+ convert(varchar,i.value)+',',','+LD.Products+',')>0
    )
))
AND (@producttypeofinterestcount = 0 OR (
 EXISTS 
    ( 
        SELECT * 
        FROM @ProductTypeOfInterest AS i 
        WHERE 
            CharIndex(','+ convert(varchar,i.value)+',',','+LD.ProductTypes+',')>0
    )
))
AND (@StatusList IS NULL or CHARINDEX(','+ convert(varchar,LD.StatusID)+',',','+@StatusList+',')>0)

)X
) outtbl


SELECT C.*, dbo.LeadHasActivity(c.LeadID, 0,@UserId,@IsAdmin) as LeadHasActivity,
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = C.LeadID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@end + @Start) OR @end = -1)

If (OBJECT_ID('tempdb..#tmptbl') Is Not Null)
Begin
Drop Table #tmptbl
End


END

SET ARITHABORT OFF
GO