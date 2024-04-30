SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_QUOTE_LIST](      
@Start AS BIGINT,      
@Length AS BIGINT,      
@SortBy as int ,      
@SortOrder as Nvarchar(max),      
@RoleID AS INT,      
@UserID AS INT,      
@IsAdmin AS bit,      
@EntityIDs AS Nvarchar(max),      
@DocIDs AS Nvarchar(max),      
@StatusList AS Nvarchar(max),      
@EntityName as Nvarchar(max),      
@AreaCountry as Nvarchar(max),      
@DivisionList as Nvarchar(max),      
@SalesConsultantList as Nvarchar(max),      
@DocID as Int,      
@Descr as Nvarchar(max),      
@AttentionOf as Int,      
@FromDate as Datetime,      
@ToDate as Datetime,      
@CFromDate as Datetime,      
@CreatedBy as Int,      
@CToDate as Datetime,      
@AssetList as Nvarchar(max),      
@ShowLatestRevised as bit,      
@ContactName as Nvarchar(max),      
@IsDeallink bit = null,      
@JobNumber as Nvarchar(max),      
@TimelineStatusList nvarchar(max) = null,      
@TimelineDateFrom datetime = null,      
@TimelineDateTo datetime = null,      
@QuoteTypeList nvarchar(max) = null,      
@QuoteForList nvarchar(max) = null,      
@QuoteSourceList nvarchar(max) = null,      
@PageType nvarchar(max)=null,  
@TypeID nvarchar(max) = null,  
@SubTypeID nvarchar(max) = null,  
@Text as Nvarchar(max) = null,  
@CreatedByList nvarchar(max) = null  
)      
AS      
--Created by : BHAVESH DABHI      
--Created date : 2019/07/26      
--Modified by : Freddy Schlechter    
--Last modified : 2021/07/28      
--Comments    : Increased Currency varchar value    
BEGIN      
      
if @Length = -1 Set @Length = 9223372036854775807      
  
DECLARE @StaffID int  
DECLARE @IsSalesManager bit  
DECLARE @FilterClientSettingVal varchar(50)  
set @StaffID = (select StaffID from Users where UserID = @UserID)  
set @IsSalesManager = (select ISNULL(IsSalesManager,0) from Staff where StaffID = @StaffID)  
set @FilterClientSettingVal = (select SettingValue from SystemSetting where SettingName = 'QUOTE_FILTER_CLIENTS_TO_LOGGED_IN_SALES_REP')  
  
DECLARE @HideQuoteType int = null      
DECLARE @QuoteApproveStatus varchar(50) = null      
DECLARE @QuoteRejectedStatus varchar(50) = null      
DECLARE @B2BQuoteApproveStatus varchar(50) = null      
DECLARE @B2BQuoteRejectedStatus varchar(50) = null      
      
set @QuoteApproveStatus = (select (CASE WHEN SettingValue = '' THEN 'Accepted' ELSE SettingValue END) from SystemSetting where SettingName = 'QUOTE_ACCEPT_STATUS')      
set @QuoteRejectedStatus = (select (CASE WHEN SettingValue = '' THEN 'Rejected' ELSE SettingValue END) from SystemSetting where SettingName = 'QUOTE_REJECT_STATUS')      
set @B2BQuoteApproveStatus = (select (CASE WHEN SettingValue = '' THEN 'Accepted' ELSE SettingValue END) from SystemSetting where SettingName = 'QUOTE_B2B_ACCEPT_STATUS')      
set @B2BQuoteRejectedStatus = (select (CASE WHEN SettingValue = '' THEN 'Rejected' ELSE SettingValue END) from SystemSetting where SettingName = 'QUOTE_B2B_REJECT_STATUS')      
      
set @HideQuoteType = CAST(ISNULL((select top 1 SettingValue from SystemSetting where SettingName = 'HIDE_QUOTE_TYPE'),'0') as int)      
      
Declare @Count int=0      
Declare @Total decimal(18,2)=0      
Declare @ExclTotal decimal(18,2)      
      
IF OBJECT_ID('tempdb..#QuoteList') IS NOT NULL  
DROP TABLE #QuoteList  
      
CREATE TABLE #QuoteList  
(      
ID int IDENTITY(1,1),  
DocID bigint,      
[RowCount] int,      
SalesRepName varchar(5000),      
SalesRepImage varchar(5000),      
SalesRepID int,      
EntityID int,      
EntityName varchar(5000),      
Status varchar(5000),      
StatusID int,      
DocDate datetime,      
TotalExcl float,      
TotalIncl float,      
Description varchar(5000),      
AttentionOf int,      
Division varchar(5000),      
DivisionID int,      
ROE float,      
Revision int,      
CreatedByID int,      
CreatedBy varchar(5000),      
Currency varchar(5000),      
ClientPO varchar(5000),      
QuoteType int,      
DateCreated datetime,      
RevisionToDoc int,      
DealerClient  varchar(5000),      
DealerContact varchar(5000),      
ModifiedBy varchar(5000),      
MasterAssetID int,      
ContactName varchar(5000),      
Email varchar(5000),      
JobNumber varchar(5000),      
DocNo varchar(5000),      
isNoteCaptured bit,      
QuoteTypeName varchar(5000),      
OnlineAuthorize varchar(5000),      
SalesOrderNumber varchar(5000),      
QuoteFor varchar(5000),      
QuoteSource varchar(5000),      
TotalProfit float,      
TotalGPPerc float,      
AccountNumber varchar(5000),      
SalesOrderStatus varchar(5000),  
RejectReasonID int,  
RejectReason varchar(5000),  
EntityType varchar(5000),  
EntitySubType varchar(5000)  
)      
  
      
IF OBJECT_ID('tempdb..#QuoteView') IS NOT NULL  
DROP TABLE #QuoteView  
CREATE TABLE #QuoteView   
(   
ID int IDENTITY(1,1),  
DocID bigint,      
DocNo bigint,      
EntityID int,      
EntityContactID int,      
Company varchar(max),      
EntFirstName varchar(max),      
EntSurname varchar(max),      
Email varchar(max),      
DocStatusID int,      
DocStatus varchar(100),      
DateCompleted datetime,      
DateCreated datetime,      
FirstName varchar(max),      
SalesRepID int,      
Surname varchar(max),      
Descr varchar(max),      
DivisionID int,      
[Value] varchar(500),      
ROE float,      
RevisedToDoc bigint,      
Revision int,      
CreatedBy int,      
CFname varchar(max),      
CSname varchar(max),      
Currency varchar(100),      
MasterAssetID int,   AttentionOf int,      
Tax float,      
ClientPO varchar(500),      
QuoteType int,      
TotalExcl money,      
TotalIncl money,      
TotalCost money,      
DealerClient varchar(max),      
DealerContact varchar(max),      
ModifiedBy varchar(max),      
ProjectID varchar(max),      
B2BDealerClientID int,      
StaffPic varchar(max),      
SalesOrderNumber varchar(5000),      
QuoteForID int,      
QuoteFor varchar(max),      
QuoteSourceID int,      
QuoteSource varchar(max),      
EndDate datetime,      
TaxTypeID int,      
Memo varchar(max),      
TermCondition varchar(max),      
ScopeOfWork varchar(max),      
[Address] varchar(max),      
City varchar(max),      
Country varchar(max),      
Region varchar(max),      
Code varchar(max),      
PipelineLeadFromId int,      
LegalName varchar(max),      
B2BDealerContactID int,      
accCostOther1 int,      
accCostOther2 int,      
accCostOther3 int,      
accCostOther4 nvarchar(4000),      
accCostOther5 nvarchar(50),      
accCostOther6 nvarchar(50),      
ValueAddRep varchar(max),      
TeleSalesRep varchar(max),      
SolutionRep varchar(max),      
ValueAddRepPic varchar(max),      
TeleSalesRepPic varchar(max),      
SolutionRepPic varchar(max),      
ValueAddRepID int,      
TeleSalesRepID int,      
SolutionRepID int,      
AccountNumber varchar(5000),      
SalesOrderStatus varchar(5000),  
RejectReasonID int,  
RejectReason varchar(5000),  
EntityType varchar(5000),  
EntitySubType varchar(5000)  
)      
      
Insert Into #QuoteView      
select      
qtmaster.DocID,      
--Added Quote Revision Handling into DocID field      
left('00000000', 8- len(CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) ELSE  qtmaster.DocID END)) + convert(varchar,CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) 
 
    
ELSE  qtmaster.DocID END) as [DocNo],      
qtmaster.EntityID,      
ent_cont.EntityContactID,      
ent.Company,      
ent_cont.FirstName AS EntFirstName,      
ent_cont.Surname AS EntSurname,      
ent_cont.Email,      
QStatus.LookupID as DocStatusID ,      
qtmaster.DocStatus,      
qtmaster.DateCompleted,      
qtmaster.DateCreated,      
salrep.FirstName,      
qtmaster.SalesRepID,      
salrep.Surname,      
qtmaster.Descr,      
qtmaster.DivisionID,      
div.Value,      
qtmaster.ROE,      
qtmaster.RevisedToDoc,      
qtmaster.Revision ,      
qtmaster.CreatedBy,      
usr.FirstName as CFname,      
usr.Surname as CSname,      
qtmaster.Currency,      
qtmaster.MasterAssetID,      
qtmaster.AttentionOf,      
(CASE WHEN qtmaster.TaxTypeID IS NULL THEN ISNULL(TT.TaxPercentage,TTT.TaxPercentage) ELSE qtmaster.Tax END) as Tax,      
qtmaster.ClientPO,      
qtmaster.QuoteType,      
qtitem.TotalExcl,      
qtitem.TotalIncl,      
qtitem.TotalCost,    
ISNULL(dc.Company,'') as DealerClient,      
ISNULL(dcc.FirstName +' '+ dcc.Surname,'') as DealerContact,      
usrM.FirstName +' '+usrM.Surname as ModifiedBy,      
(CASE WHEN qtmaster.ProjectID IS NOT NULL AND p.ProjectID IS NOT NULL AND qtmaster.ProjectID != p.ProjectID THEN convert(varchar,qtmaster.ProjectID) + ', ' + convert(varchar,p.ProjectID)  
WHEN qtmaster.ProjectID IS NULL AND p.ProjectID IS NOT NULL THEN convert(varchar,p.ProjectID)  
WHEN qtmaster.ProjectID IS NOT NULL AND p.ProjectID IS NULL THEN convert(varchar,qtmaster.ProjectID)  
ELSE convert(varchar,p.ProjectID) END) as ProjectID,      
qtmaster.B2BDealerClientID,      
stf.StaffPicture as StaffPic,      
qtmaster.ExportedDoc as SalesOrderNumber,      
qtmaster.QuoteForID,      
QF.Value as QuoteFor,      
qtmaster.QuoteSourceID,      
QS.Value as QuoteSource,      
qtmaster.EndDate,      
qtmaster.TaxTypeID,      
qtmaster.Memo,      
qtmaster.TermCondition,      
qtmaster.ScopeOfWork,      
qtmaster.[Address],      
qtmaster.City,      
qtmaster.Country,      
qtmaster.Region,      
qtmaster.Code,      
qtmaster.PipelineLeadFromId,      
ent.LegalName,      
qtmaster.B2BDealerContactID,      
qtmaster.accCostOther1,      
qtmaster.accCostOther2,      
qtmaster.accCostOther3,      
qtmaster.accCostOther4,      
qtmaster.accCostOther5,      
qtmaster.accCostOther6,      
va.Firstname + ' ' + va.Surname as ValueAddRep,    
ts.Firstname + ' ' + ts.Surname as TeleSalesRep,      
sr.Firstname + ' ' + sr.Surname as SolutionRep,      
vas.StaffPicture as ValueAddRepPic,      
tss.StaffPicture as TeleSalesRepPic,      
srs.StaffPicture as SolutionRepPic,      
qtmaster.ValueAddRepID,      
qtmaster.TeleSalesRepID,      
qtmaster.SolutionRepID,      
ent.accountnum as AccountNumber,      
qtmaster.ExportedOrderStatus as SalesOrderStatus ,  
qtmaster.RejectReasonID,  
RR.Value as RejectReason,  
et.Value as EntityType,  
est.Value as EntitySubType  
from COST_ESTIMATE_MASTER qtmaster      
Left join  (Select EntityID, Company, LegalName, TaxTypeID, EntityTypeID, entitysubtypeid, accountnum, SalesConsID From Entity) ent      
on qtmaster.EntityID = ent.EntityID      
left join (Select EntityContactID, EntityID, FirstName, Surname, Email From EntityContact) ent_cont      
on qtmaster.AttentionOf = ent_cont.EntityContactID      
left join (Select UserID, StaffID, FirstName, Surname From Users) salrep      
on qtmaster.SalesRepID = salrep.UserID      
left join (Select StaffId, FirstName, Surname, StaffPicture From Staff) stf      
on salrep.staffid = stf.StaffID      
left join (Select UserID, StaffID, FirstName, Surname From Users) va      
on qtmaster.ValueAddRepID = va.StaffID      
left join (Select StaffId, FirstName, Surname, StaffPicture From Staff) vas      
on va.staffid = vas.StaffID      
left join (Select UserID, StaffID, FirstName, Surname From Users) ts      
on qtmaster.TeleSalesRepID = ts.StaffID      
left join (Select StaffId, FirstName, Surname, StaffPicture From Staff) tss      
on ts.staffid = tss.StaffID      
left join (Select UserID, StaffID, FirstName, Surname From Users) sr      
on qtmaster.SolutionRepID = sr.StaffID      
left join (Select StaffId, FirstName, Surname, StaffPicture From Staff) srs      
on sr.staffid = srs.StaffID      
left join (Select SUM(qtitem.PriceEx * qtitem.Qty* ((100 - (qtitem.DiscPerc)) / 100)) as TotalExcl,  
    SUM(qtitem.PriceEx * qtitem.Qty * ((100 - (qtitem.DiscPerc)) / 100)* ((ISNULL(qtitem.Tax,1)) / 100 + 1)) as TotalIncl,  
    SUM(qtitem.CostPriceEx * qtitem.Qty) as TotalCost,  
    qtitem.DocID  
    From COST_ESTIMATE_DETAIL qtitem      
   Group By qtitem.DocID) qtitem    
on qtmaster.DocID = qtitem.DocID      
LEFT JOIN AccTaxType TT      
ON ent.TaxTypeID = TT.TaxTypeID      
LEFT JOIN AccTaxType TTT      
ON  TTT.IsDefault = 1      
left join Lookup div      
on  qtmaster.DivisionID = div.LookupID      
left join (select * from Lookup where Class = 'QuoteStatus') QStatus      
on  qtmaster.DocStatus = QStatus.Value      
left join Lookup QF      
on  qtmaster.QuoteForID = QF.LookupID      
left join Lookup QS      
on  qtmaster.QuoteSourceID = QS.LookupID    
left join Lookup RR      
on  qtmaster.RejectReasonID = RR.LookupID    
left join Lookup et      
on  ent.EntityTypeID = et.LookupID    
left join LinkLookup est      
on  ent.entitysubtypeid = est.LinkLookupID    
left join (Select UserID, StaffID, FirstName, Surname From Users) usr      
on qtmaster.CreatedBy = usr.UserID      
left join (Select UserID, StaffID, FirstName, Surname From Users) usrM      
on qtmaster.ModifiedBy = usrM.UserID      
left join B2B_DealerClients dc      
on qtmaster.B2BDealerClientID = dc.DealerClientID      
left join B2B_DealerContacts dcc      
on qtmaster.B2BDealerContactID = dcc.DealerContactID      
left join (Select EntityID, ProjectID, CEDocID From Projects) p      
on qtmaster.DocID = p.CEDocID       
where ISNULL(qtmaster.Archived,0) = 0 AND      
QStatus.Class = 'QuoteStatus' AND      
(@HideQuoteType = 0 OR (ISNULL(qtmaster.QuoteType,2) != @HideQuoteType))      
AND (@FromDate IS NULL OR CAST(qtmaster.DateCompleted as DATE) >= CAST(@FromDate as DATE))      
and (@ToDate IS NULL OR CAST(qtmaster.DateCompleted as DATE) <= CAST(@ToDate as DATE))      
and (@CFromDate IS NULL OR CAST(qtmaster.DateCreated as DATE) >= CAST(@CFromDate as DATE))      
and (@CToDate IS NULL OR CAST(qtmaster.DateCreated as DATE) <= CAST(@CToDate as DATE))      
and (@CreatedBy IS NULL OR qtmaster.CreatedBy = @CreatedBy)      
and (@AttentionOf IS NULL OR qtmaster.AttentionOf = @AttentionOf)      
and (@ContactName IS NULL OR ((ent_cont.FirstName + ' ' + ent_cont.Surname) LIKE '%'+@ContactName+'%') OR (ent_cont.Email LIKE '%'+@ContactName+'%')  OR (ent.Company LIKE '%'+@ContactName+'%')  )      
and (@JobNumber IS NULL OR convert(varchar,qtmaster.ProjectID) LIKE '%'+@JobNumber+'%' OR convert(varchar,p.ProjectID) LIKE '%'+@JobNumber+'%')      
AND (@TypeID IS NULL OR CHARINDEX(','+CONVERT(varchar,ent.EntityTypeID)+',',','+@TypeID+',')>0)  
AND (@SubTypeID IS NULL OR CHARINDEX(','+CONVERT(varchar,ent.entitysubtypeid)+',',','+@TypeID+',')>0)  
and (@Descr IS NULL OR qtmaster.Descr LIKE '%' + @Descr + '%' OR left('00000000', 8- len(CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) ELSE  qtmaster.DocID END)) + convert(varchar,CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) ELSE  qtmaster.DocID END) LIKE '%' + @Descr + '%')      
and (@EntityName IS NULL  OR (ISNULL(ent.Company,'') + ISNULL(' - '+ ent.accountnum,'')) LIKE '%'+@EntityName+'%' OR ent.Company LIKE '%' + @EntityName + '%')  
and (@Text IS NULL OR ent.Company LIKE '%' + @Text + '%' OR qtmaster.Descr LIKE '%' + @Text + '%' OR left('00000000', 8- len(CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) ELSE  qtmaster.DocID END)) + convert(
varchar,CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) ELSE  qtmaster.DocID END) LIKE '%' + @Text + '%'  
OR QStatus.Value LIKE '%' + @Text + '%' OR QF.Value LIKE '%' + @Text + '%' OR QS.Value LIKE '%' + @Text + '%' OR ent_cont.FirstName LIKE '%' + @Text + '%' OR ent_cont.Surname LIKE '%' + @Text + '%'  OR salrep.FirstName LIKE '%' + @Text + '%' OR salrep.Surname LIKE '%' + @Text + '%' )      
AND (@AreaCountry IS NULL OR qtmaster.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))      
and (@EntityIDs is null or @EntityIDs = '' OR CharIndex(',' + convert(varchar,qtmaster.EntityID ) +',' ,  ',' + @EntityIDs + ',') > 0)      
and (@DocIDs is null or @DocIDs = '' OR CharIndex(',' + convert(varchar,qtmaster.DocID ) +',' ,  ',' + @DocIDs + ',') > 0)      
and (@StatusList is null or @StatusList = '' OR CharIndex(',' + convert(varchar,qtmaster.DocStatus ) +',' ,  ',' + @StatusList + ',') > 0)      
and (@SalesConsultantList is null or @SalesConsultantList = '' OR CharIndex(',' + convert(varchar,qtmaster.SalesRepID ) +',' ,  ',' + @SalesConsultantList + ',') > 0)      
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,qtmaster.DivisionID ) +',' ,  ',' + @DivisionList + ',') > 0)      
and (@AssetList is null or @AssetList = '' OR CharIndex(',' + convert(varchar,qtmaster.MasterAssetID ) +',' ,  ',' + @AssetList + ',') > 0)      
and (@QuoteForList is null or @QuoteForList = '' OR CharIndex(',' + convert(varchar,qtmaster.QuoteForID ) +',' ,  ',' + @QuoteForList + ',') > 0)      
and (@CreatedByList is null or @CreatedByList = '' OR CharIndex(',' + convert(varchar,qtmaster.CreatedBy ) +',' ,  ',' + @CreatedByList + ',') > 0)      
and (@QuoteSourceList is null or @QuoteSourceList = '' OR CharIndex(',' + convert(varchar,qtmaster.QuoteSourceID ) +',' ,  ',' + @QuoteSourceList + ',') > 0)    
AND ((@ShowLatestRevised = 1 and (qtmaster.DocID in (select DOCID from COST_ESTIMATE_MASTER where Revision is null) OR      
qtmaster.DocID IN (select MAX(DOCID) from COST_ESTIMATE_MASTER where RevisedToDoc is not null group by RevisedToDoc)))      
OR ISNULL(@ShowLatestRevised,0) = 0)    
AND ((@IsAdmin = 1 OR (@IsAdmin = 0 AND @IsSalesManager = 1) OR (@IsAdmin = 0 AND @IsSalesManager = 0 AND (@FilterClientSettingVal = 'TRUE' AND ent.SalesConsID = @StaffID) OR @FilterClientSettingVal != 'TRUE')))  
AND ((ISNULL(@IsDeallink, 0) = 0 AND (@DocID IS NULL OR qtmaster.DocID = @DocID OR qtmaster.RevisedToDoc = @DocID)) OR      
(@IsDeallink = 1      
AND      
(      
qtmaster.DocID = ISNULL(@DocID, 0)      
OR      
(qtmaster.DocID NOT IN (SELECT DocID FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL))      
)      
))      
      
AND (@QuoteTypeList IS NULL OR      
CharIndex(',' + (CASE WHEN qtmaster.QuoteType =1 THEN IIF(qtmaster.B2BDealerClientID is not null,'B2C Quote','B2B Order') WHEN qtmaster.QuoteType = 3 THEN 'Roller Blinds' WHEN qtmaster.QuoteType = 4 THEN 'Pricing Calculation' ELSE 'Standard Quote' END) +
'  
    
,' ,  ',' + @QuoteTypeList + ',') > 0)      
      
AND ((@TimelineStatusList IS NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR      
(@TimelineStatusList IS NOT NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND qtmaster.DocID IN (select lst.DocID from COST_ESTIMATE_STATUS_LOG lst where CHARINDEX(','+ convert(varchar,lst.NewDocStatus)+',',','+@TimelineStatusList+',')>0)
  
    
) OR      
(@TimelineStatusList IS NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND qtmaster.DocID IN (select lst.DocID from COST_ESTIMATE_STATUS_LOG lst where CAST(lst.DateChanged as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.DateChanged as DATE) <= CAST(@TimelineDateTo as DATE))) OR      
(@TimelineStatusList IS NOT NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND qtmaster.DocID IN (select lst.DocID from COST_ESTIMATE_STATUS_LOG lst where  CAST(lst.DateChanged as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.DateChanged as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.NewDocStatus)+',',','+@TimelineStatusList+',')>0))      
)    
      
INSERT INTO #QuoteList(DocID,[RowCount],SalesRepName,SalesRepImage,SalesRepID,EntityID,EntityName,Status,StatusID,DocDate,TotalExcl,TotalIncl,      
Description,AttentionOf,Division,DivisionID,ROE,Revision,CreatedByID,CreatedBy,Currency,ClientPO,QuoteType,DateCreated,      
RevisionToDoc,DealerClient,DealerContact,ModifiedBy,MasterAssetID, ContactName, Email,JobNumber,DocNo,isNoteCaptured,QuoteTypeName,OnlineAuthorize,SalesOrderNumber,      
QuoteFor,QuoteSource,TotalProfit,TotalGPPerc,AccountNumber,SalesOrderStatus,RejectReasonID,RejectReason,EntityType,EntitySubType)      
select q.DocID,0,q.FirstName +' '+q.Surname,s.StaffPicture,q.SalesRepID,q.EntityID,q.Company,q.DocStatus,q.DocStatusID,      
q.DateCompleted,q.TotalExcl,q.TotalIncl,q.Descr,q.AttentionOf,q.Value,q.DivisionID,q.ROE,q.Revision,q.CreatedBy,q.CFname +' '+q.CSname,      
q.Currency,q.ClientPO,q.QuoteType,q.DateCreated,q.RevisedToDoc,q.DealerClient,q.DealerContact,q.ModifiedBy,q.MasterAssetID, (ISNULL(q.EntFirstName,'') +' '+ ISNULL(q.EntSurname,'')) as ContactName, q.Email,      
q.ProjectID as JobNumber,q.DocNo,      
(CASE WHEN (select COUNT(*) from Notes where QuoteID = q.DocID) > 0 THEN 1 ELSE 0 END) as isNoteCaptured,      
CASE WHEN q.QuoteType =1 THEN IIF(q.B2BDealerClientID is not null,'B2C Quote','B2B Order') WHEN q.QuoteType = 3 THEN 'Roller Blinds' WHEN q.QuoteType = 4 THEN 'Pricing Calculation' ELSE 'Standard Quote' END QuoteTypeName,      
(select top 1 ISNULL(IPAddress,'') + ' | ' +      
(CASE WHEN cesl.OnlineApprover IS NULL THEN (ISNULL(su.FirstName,'') +' '+ISNULL(su.Surname,'')) ELSE (ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,'')) END) + ' | '      
+ Convert(varchar,cesl.DateChanged,120) from COST_ESTIMATE_STATUS_LOG cesl      
left join EntityContact ec on cesl.OnlineApprover = ec.EntityContactID      
left join Users su on cesl.UserID = su.UserID      
where cesl.DocID = q.DocID AND (NewDocStatus = (CASE WHEN q.QuoteType = 1 THEN @B2BQuoteApproveStatus ELSE @QuoteApproveStatus END)      
OR NewDocStatus = (CASE WHEN q.QuoteType = 1 THEN @B2BQuoteRejectedStatus ELSE @QuoteRejectedStatus END)) order by cesl.DateChanged desc) as OnlineAuthorize,      
q.SalesOrderNumber,q.QuoteFor,q.QuoteSource,      
(CASE WHEN ISNULL(q.TotalExcl,0) > 0 THEN q.TotalExcl - q.TotalCost ELSE 0 END) as TotalProfit,      
(CASE WHEN ISNULL(q.TotalExcl,0) > 0 THEN ((q.TotalExcl - q.TotalCost) * 100) / q.TotalExcl ELSE 0 END) as TotalGPPerc,      
q.AccountNumber,q.SalesOrderStatus,q.RejectReasonID,q.RejectReason,q.EntityType,q.EntitySubType  
from #QuoteView q      
LEFT JOIN Users u on q.SalesRepID = u.UserID      
LEFT JOIN Staff s on u.StaffID = s.StaffID      
--where      
--(@HideQuoteType = 0 OR (ISNULL(q.QuoteType,2) != @HideQuoteType))      
--AND (@FromDate IS NULL OR CAST(q.DateCompleted as DATE) >= CAST(@FromDate as DATE))      
--and (@ToDate IS NULL OR CAST(q.DateCompleted as DATE) <= CAST(@ToDate as DATE))      
--and (@CFromDate IS NULL OR CAST(q.DateCreated as DATE) >= CAST(@CFromDate as DATE))      
--and (@CToDate IS NULL OR CAST(q.DateCreated as DATE) <= CAST(@CToDate as DATE))      
--and (@CreatedBy IS NULL OR q.CreatedBy = @CreatedBy)      
--and (@AttentionOf IS NULL OR q.AttentionOf = @AttentionOf)      
--and (@ContactName IS NULL OR ((q.EntFirstName + ' ' + q.EntSurname) LIKE '%'+@ContactName+'%') OR (q.Email LIKE '%'+@ContactName+'%'))      
--and (@JobNumber IS NULL OR convert(varchar,q.ProjectID) LIKE '%'+@JobNumber+'%')      
--and (@Descr IS NULL OR q.Descr LIKE '%' + @Descr + '%' OR q.DocNo LIKE '%' + @Descr + '%')      
--and (@EntityName IS NULL OR q.Company LIKE '%' + @EntityName + '%')      
--AND (@AreaCountry IS NULL OR q.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))      
--and (@EntityIDs is null or @EntityIDs = '' OR CharIndex(',' + convert(varchar,q.EntityID ) +',' ,  ',' + @EntityIDs + ',') > 0)      
--and (@DocIDs is null or @DocIDs = '' OR CharIndex(',' + convert(varchar,q.DocID ) +',' ,  ',' + @DocIDs + ',') > 0)      
--and (@StatusList is null or @StatusList = '' OR CharIndex(',' + convert(varchar,q.DocStatus ) +',' ,  ',' + @StatusList + ',') > 0)      
--and (@SalesConsultantList is null or @SalesConsultantList = '' OR CharIndex(',' + convert(varchar,q.SalesRepID ) +',' ,  ',' + @SalesConsultantList + ',') > 0)      
--and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,q.DivisionID ) +',' ,  ',' + @DivisionList + ',') > 0)      
--and (@AssetList is null or @AssetList = '' OR CharIndex(',' + convert(varchar,q.MasterAssetID ) +',' ,  ',' + @AssetList + ',') > 0)      
--and (@QuoteForList is null or @QuoteForList = '' OR CharIndex(',' + convert(varchar,q.QuoteForID ) +',' ,  ',' + @QuoteForList + ',') > 0)      
--and (@QuoteSourceList is null or @QuoteSourceList = '' OR CharIndex(',' + convert(varchar,q.QuoteSourceID ) +',' ,  ',' + @QuoteSourceList + ',') > 0)      
--AND ((@isHideOldRivised = 1 and (q.DocID in (select DOCID from COST_ESTIMATE_MASTER where Revision is null) OR      
--q.DocID IN (select MAX(DOCID) from COST_ESTIMATE_MASTER where RevisedToDoc is not null group by RevisedToDoc)))      
--OR ISNULL(@isHideOldRivised,0) = 0)    
--AND ((@FilterClientSettingVal = 'TRUE' AND ent.SalesConsID = @StaffID) OR @FilterClientSettingVal != 'TRUE')  
--AND ((ISNULL(@IsDeallink, 0) = 0 AND (@DocID IS NULL OR q.DocID = @DocID OR q.RevisedToDoc = @DocID)) OR      
--(@IsDeallink = 1      
--AND      
--(      
--q.DocID = ISNULL(@DocID, 0)      
--OR      
--(q.DocID NOT IN (SELECT DocID FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL))      
--)      
--))      
      
--AND (@QuoteTypeList IS NULL OR      
--CharIndex(',' + (CASE WHEN q.QuoteType =1 THEN IIF(q.B2BDealerClientID is not null,'B2C Quote','B2B Order') WHEN q.QuoteType = 3 THEN 'Roller Blinds' WHEN q.QuoteType = 4 THEN 'Pricing Calculation' ELSE 'Standard Quote' END) +',' ,  ',' + @QuoteTypeList + ',') > 0)      
      
--AND ((@TimelineStatusList IS NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR      
--(@TimelineStatusList IS NOT NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND q.DocID IN (select lst.DocID from COST_ESTIMATE_STATUS_LOG lst where CHARINDEX(','+ convert(varchar,lst.NewDocStatus)+',',','+@TimelineStatusList+',')>0)) OR 
 
    
    
--(@TimelineStatusList IS NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND q.DocID IN (select lst.DocID from COST_ESTIMATE_STATUS_LOG lst where CAST(lst.DateChanged as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.DateChanged as DATE) <= CAST(@TimelineDateTo as DATE))) OR      
--(@TimelineStatusList IS NOT NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND q.DocID IN (select lst.DocID from COST_ESTIMATE_STATUS_LOG lst where  CAST(lst.DateChanged as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.DateChanged as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.NewDocStatus)+',',','+@TimelineStatusList+',')>0))      
--)      
      
      
set @Count = (select COUNT(DocID) from #QuoteList)      
      
update #QuoteList      
set [RowCount] = @Count      
      
      
SELECT @ExclTotal = SUM(finres.TotalExcl),@Total = SUM(finres.TotalIncl)      
        FROM ( SELECT      
            res.[TotalExcl] AS [TotalExcl],      
res.[TotalIncl] AS [TotalIncl]      
            FROM          
(SELECT DISTINCT      
                CASE WHEN (q.RevisionToDoc IS NULL) THEN q.[DocID] ELSE q.RevisionToDoc END AS DocID      
                FROM #QuoteList AS q ) AS Disq      
            OUTER APPLY        
(SELECT TOP (1) q11.[TotalExcl] AS [TotalExcl], q11.[TotalIncl] AS [TotalIncl]      
                FROM ( SELECT      
                    q1.[DateCreated] AS [DateCreated],      
                    q1.[TotalExcl] AS [TotalExcl],      
q1.[TotalIncl] AS [TotalIncl],      
q1.DocID,      
q1.RevisionToDoc      
                    FROM #QuoteList AS q1      
                    WHERE (Disq.DocID =      
(CASE WHEN (q1.RevisionToDoc IS NULL)      
THEN q1.[DocID] ELSE q1.RevisionToDoc END))      
                )  AS q11      
        ORDER BY q11.[DateCreated] DESC ) AS res      
        )  AS finres      
      
DECLARE @UserModuleID int  
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'Quote')  
  
select *,  
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID =q.DocID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded  
from #QuoteList q      
order by      
CASE WHEN @SortBy = 0 AND @SortOrder is null      
THEN DocID END DESC,      
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'      
THEN DocID END ASC,      
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'      
THEN DocID END DESC,      
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'      
THEN EntityName END ASC,        CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'      
THEN EntityName END DESC,      
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'      
THEN Status END ASC,      
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'      
THEN Status END DESC,      
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'      
THEN DocDate END ASC,      
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'      
THEN DocDate END DESC,      
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'      
THEN TotalExcl END ASC,      
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'      
THEN TotalExcl END DESC,      
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'      
THEN TotalIncl END ASC,      
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'      
THEN TotalIncl END DESC,      
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'      
THEN SalesRepName END ASC,      
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'      
THEN SalesRepName END DESC,      
CASE WHEN @SortBy = 9 AND @SortOrder = 'asc'      
THEN Description END ASC,      
  CASE WHEN @SortBy = 9 AND @SortOrder = 'desc'      
THEN Description END DESC,      
CASE WHEN @SortBy = 10 AND @SortOrder = 'asc'      
THEN Division END ASC,      
  CASE WHEN @SortBy = 10 AND @SortOrder = 'desc'      
THEN Division END DESC,      
CASE WHEN @SortBy = 11 AND @SortOrder = 'asc'      
THEN ROE END ASC,      
  CASE WHEN @SortBy = 11 AND @SortOrder = 'desc'      
THEN ROE END DESC,      
CASE WHEN @SortBy = 12 AND @SortOrder = 'asc'      
THEN Revision END ASC,      
  CASE WHEN @SortBy = 12 AND @SortOrder = 'desc'      
THEN Revision END DESC,      
CASE WHEN @SortBy = 13 AND @SortOrder = 'asc'      
THEN ClientPO END ASC,      
  CASE WHEN @SortBy = 13 AND @SortOrder = 'desc'      
THEN ClientPO END DESC,      
CASE WHEN @SortBy = 14 AND @SortOrder = 'asc'      
THEN CreatedBy END ASC,      
  CASE WHEN @SortBy = 14 AND @SortOrder = 'desc'      
THEN CreatedBy END DESC,      
CASE WHEN @SortBy = 15 AND @SortOrder = 'asc'      
THEN Currency END ASC,      
  CASE WHEN @SortBy = 15 AND @SortOrder = 'desc'      
THEN Currency END DESC,      
CASE WHEN @SortBy = 16 AND @SortOrder = 'asc'      
THEN DateCreated END ASC,      
  CASE WHEN @SortBy = 16 AND @SortOrder = 'desc'      
THEN DateCreated END DESC,      
CASE WHEN @SortBy = 17 AND @SortOrder = 'asc'      
THEN StatusID END ASC,      
CASE WHEN @SortBy = 17 AND @SortOrder = 'desc'      
THEN StatusID END DESC,      
CASE WHEN @SortBy = 19 AND @SortOrder = 'asc'      
THEN DealerClient END ASC,      
CASE WHEN @SortBy = 19 AND @SortOrder = 'desc'      
THEN DealerClient END DESC,      
CASE WHEN @SortBy = 20 AND @SortOrder = 'asc'      
THEN DealerContact END ASC,      
  CASE WHEN @SortBy = 20 AND @SortOrder = 'desc'      
THEN DealerContact END DESC,      
CASE WHEN @SortBy = 21 AND @SortOrder = 'asc'      
THEN ModifiedBy END ASC,      
  CASE WHEN @SortBy = 21 AND @SortOrder = 'desc'      
THEN ModifiedBy END DESC,      
CASE WHEN @SortBy = 22 AND @SortOrder = 'asc'      
THEN Contactname END ASC,      
  CASE WHEN @SortBy = 22 AND @SortOrder = 'desc'      
THEN Contactname END DESC,      
CASE WHEN @SortBy = 23 AND @SortOrder = 'asc'      
THEN Email END ASC,      
  CASE WHEN @SortBy = 23 AND @SortOrder = 'desc'      
THEN Email END DESC,      
CASE WHEN @SortBy = 24 AND @SortOrder = 'asc'      
THEN JobNumber END ASC,      
  CASE WHEN @SortBy = 24 AND @SortOrder = 'desc'      
THEN JobNumber END DESC,      
CASE WHEN @SortBy = 25 AND @SortOrder = 'asc'      
THEN DocNo END ASC,      
  CASE WHEN @SortBy = 25 AND @SortOrder = 'desc'      
THEN DocNo END DESC,      
CASE WHEN @SortBy = 26 AND @SortOrder = 'asc'      
THEN DocID END ASC,      
  CASE WHEN @SortBy = 26 AND @SortOrder = 'desc'      
THEN DocID END DESC,      
  CASE WHEN @SortBy = 27 AND @SortOrder = 'asc'      
THEN QuoteTypeName END ASC,      
  CASE WHEN @SortBy = 27 AND @SortOrder = 'desc'      
THEN QuoteTypeName END DESC,      
CASE WHEN @SortBy = 28 AND @SortOrder = 'asc'      
THEN OnlineAuthorize END ASC,      
  CASE WHEN @SortBy = 28 AND @SortOrder = 'desc'      
THEN OnlineAuthorize END DESC,      
CASE WHEN @SortBy = 29 AND @SortOrder = 'asc'      
THEN SalesOrderNumber END ASC,      
  CASE WHEN @SortBy = 29 AND @SortOrder = 'desc'      
THEN SalesOrderNumber END DESC,      
CASE WHEN @SortBy = 30 AND @SortOrder = 'asc'      
THEN QuoteFor END ASC,      
  CASE WHEN @SortBy = 30 AND @SortOrder = 'desc'      
THEN QuoteFor END DESC,      
CASE WHEN @SortBy = 31 AND @SortOrder = 'asc'      
THEN QuoteSource END ASC,      
  CASE WHEN @SortBy = 31 AND @SortOrder = 'desc'      
THEN QuoteSource END DESC,  
CASE WHEN @SortBy = 32 AND @SortOrder = 'asc'      
THEN TotalProfit END ASC,      
  CASE WHEN @SortBy = 32 AND @SortOrder = 'desc'      
THEN TotalProfit END DESC,  
CASE WHEN @SortBy = 33 AND @SortOrder = 'asc'      
THEN TotalGPPerc END ASC,      
  CASE WHEN @SortBy = 33 AND @SortOrder = 'desc'      
THEN TotalGPPerc END DESC,  
CASE WHEN @SortBy = 34 AND @SortOrder = 'asc'      
THEN AccountNumber END ASC,      
  CASE WHEN @SortBy = 34 AND @SortOrder = 'desc'      
THEN AccountNumber END DESC,  
CASE WHEN @SortBy = 35 AND @SortOrder = 'asc'      
THEN SalesOrderStatus END ASC,      
  CASE WHEN @SortBy = 35 AND @SortOrder = 'desc'      
THEN SalesOrderStatus END DESC,  
CASE WHEN @SortBy = 36 AND @SortOrder = 'asc'      
THEN RejectReason END ASC,      
  CASE WHEN @SortBy = 36 AND @SortOrder = 'desc'      
THEN RejectReason END DESC,  
CASE WHEN @SortBy = 37 AND @SortOrder = 'asc'      
THEN EntityType END ASC,      
  CASE WHEN @SortBy = 37 AND @SortOrder = 'desc'      
THEN EntityType END DESC,  
CASE WHEN @SortBy = 38 AND @SortOrder = 'asc'      
THEN EntitySubType END ASC,      
  CASE WHEN @SortBy = 38 AND @SortOrder = 'desc'      
THEN EntitySubType END DESC  
OFFSET     @Start ROWS       -- skip 10 rows      
FETCH NEXT @Length ROWS ONLY      
      
      
Declare @StatusSummary Table      
(      
Status varchar(5000),      
Count int,      
TotalIncl decimal(18,2),      
TotalExcl decimal(18,2)      
)      
      
INSERT INTO @StatusSummary      
select l.Value,lCount.Count,lCount.TotalIncl,lCount.TotalExcl from lookup l      
lEFT JOIN (      
Select Count(q.DocID) as Count,      
Sum(TotalIncl) as TotalIncl,      
Sum(TotalExcl) as TotalExcl      
,q.Status as Status      
from #QuoteList q      
Group by Status      
) lCount      
ON l.Value=lCount.Status      
where l.Class='QuoteStatus'      
      
select ISNULL(@Total,0)      
      
select ISNULL(@ExclTotal,0)      
      
select Status,ISNULL(Count,0) as [Count],ISNULL(TotalIncl,0) as Value from @StatusSummary      
      
select Status,ISNULL(Count,0) as [Count],ISNULL(TotalExcl,0) as Value from @StatusSummary      
      
Declare @StatusViewColumn Table      
(      
StatusID int,      
Color nvarchar(max),      
Position int      
)      
      
insert into @StatusViewColumn      
select StatusID,StatusColor,Position from StatusViewColumn      
where UserID=@UserID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0) = 0      
      
Declare @UserCount int=0      
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)      
if @UserCount = 0      
BEGIN      
insert into @StatusViewColumn      
select StatusID,StatusColor,Position from StatusViewColumn      
where RoleID=@RoleID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0) = 0      
END      
      
select SL.StatusID,      
(Case WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),SL.Value) ELSE CONVERT(decimal(18,2),ISNULL(SLCOUNT.TotalExcl,0)) END) as Value,      
UPPER(SL.Status) as Status,ISNULL(SLCOUNT.Count, SL.Count) as Count,      
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from      
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='QuoteStatus'      
union  
select 0 as StatusID,@Count as Count, 'TOTAL EX.' as Status,@ExclTotal as Value) SL      
JOIN @StatusViewColumn SVC      
ON SL.StatusID = SVC.StatusID      
lEFT JOIN @StatusSummary SLCOUNT      
ON SL.Status=SLCOUNT.Status      
order by SVC.Position      
END
GO