SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_DEAL_QUOTE_LIST](
@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@EntityIDs AS Nvarchar(max),
@DocID as Int
)
AS 
--Created by : Mubin Saiyed
--Created date : 2019/07/26
--Modified by : Hemendra 
--Last modified :  2026/04/15
--Comments    :  Removed Status condition for Quoute
BEGIN

if @Length = -1 Set @Length = 9223372036854775807 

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

Declare @QuoteList Table
(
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
TtlQty float,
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
SalesOrderStatus varchar(5000)
)

DECLARE @QuoteView as TABLE
(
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
	Currency varchar(10),
	MasterAssetID int,
	AttentionOf int,
	Tax float,
	ClientPO varchar(500),
	QuoteType int,
	TtlQty float,
	TotalExcl money,
	TotalIncl money,
	TotalCost money,
	DealerClient varchar(max),
	DealerContact varchar(max),
	ModifiedBy varchar(max),
	ProjectID int,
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
	SalesOrderStatus varchar(5000)
)

Insert Into @QuoteView
select 
qtmaster.DocID, 
--Added Quote Revision Handling into DocID field
left('00000000', 8- len(CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) ELSE  qtmaster.DocID END)) + convert(varchar,CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) ELSE  qtmaster.DocID END) as [DocNo],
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
Sum(isnull(qtitem.Qty,0)) as TtlQty,
SUM(qtitem.PriceEx * qtitem.Qty* ((100 - (qtitem.DiscPerc)) / 100)) as TotalExcl,
SUM(qtitem.PriceEx * qtitem.Qty * ((100 - (qtitem.DiscPerc)) / 100)* ((CASE WHEN qtitem.TaxTypeID IS NULL THEN ISNULL(TT.TaxPercentage,TTT.TaxPercentage) ELSE qtitem.Tax END) / 100 + 1)) as TotalIncl,
SUM(qtitem.CostPriceEx * qtitem.Qty) as TotalCost,
ISNULL(dc.Company,'') as DealerClient,
ISNULL(dcc.FirstName +' '+ dcc.Surname,'') as DealerContact,
usrM.FirstName +' '+usrM.Surname as ModifiedBy,
qtmaster.ProjectID,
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
qtmaster.ExportedOrderStatus as SalesOrderStatus
from COST_ESTIMATE_MASTER qtmaster
join  Entity ent
on qtmaster.EntityID = ent.EntityID
left join EntityContact ent_cont
on qtmaster.AttentionOf = ent_cont.EntityContactID
left join Users salrep
on qtmaster.SalesRepID = salrep.UserID
left join Staff stf
on salrep.staffid = stf.StaffID
left join Users va
on qtmaster.ValueAddRepID = va.StaffID
left join Staff vas
on va.staffid = vas.StaffID
left join Users ts
on qtmaster.TeleSalesRepID = ts.StaffID
left join Staff tss
on ts.staffid = tss.StaffID
left join Users sr
on qtmaster.SolutionRepID = sr.StaffID
left join Staff srs
on sr.staffid = srs.StaffID
left join COST_ESTIMATE_DETAIL qtitem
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
left join Users usr
on qtmaster.CreatedBy = usr.UserID
left join Users usrM
on qtmaster.ModifiedBy = usrM.UserID
left join B2B_DealerClients dc
on qtmaster.B2BDealerClientID = dc.DealerClientID
left join B2B_DealerContacts dcc
on qtmaster.B2BDealerContactID = dcc.DealerContactID
left join (select * from Projects where isJob = 1) p
on qtmaster.ProjectID = p.ProjectID
where ISNULL(qtmaster.Archived,0) = 0 AND
QStatus.Class = 'QuoteStatus' AND 
(@HideQuoteType = 0 OR (ISNULL(qtmaster.QuoteType,2) != @HideQuoteType))
and (@EntityIDs is null or @EntityIDs = '' OR CharIndex(',' + convert(varchar,qtmaster.EntityID ) +',' ,  ',' + @EntityIDs + ',') > 0) 
AND ((
qtmaster.DocID = ISNULL(@DocID, 0)
OR
(qtmaster.DocID NOT IN (SELECT DocID FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL))
))
group by  qtmaster.DocID,qtmaster.EntityID, ent_cont.EntityContactID, ent.Company, ent_cont.FirstName, ent_cont.Surname, ent_cont.Email, qtmaster.DocStatus, qtmaster.DateCompleted,qtmaster.DateCreated, 
salrep.FirstName,salrep.Surname,qtmaster.Descr,div.Value,qtmaster.ROE,qtmaster.Revision,qtmaster.QuoteForID,qtmaster.QuoteSourceID,QF.Value,QS.Value
,qtmaster.CreatedBy,qtmaster.Currency,qtmaster.SalesRepID,qtmaster.DivisionID,QStatus.LookupID
,usr.FirstName,usr.Surname,qtmaster.ExportedDoc,ent.accountnum,qtmaster.ExportedOrderStatus,
qtmaster.AttentionOf,qtmaster.Tax,TT.TaxPercentage,TTT.TaxPercentage,qtmaster.TaxTypeID,qtmaster.ClientPO,qtmaster.QuoteType,qtmaster.MasterAssetID,qtmaster.RevisedToDoc,
dc.Company,dcc.FirstName,dcc.Surname,usrM.FirstName,usrM.Surname,PreviousDocID,qtmaster.ProjectID,qtmaster.B2BDealerClientID,stf.StaffPicture,qtmaster.EndDate,
qtmaster.TaxTypeID,qtmaster.Memo,qtmaster.TermCondition,qtmaster.ScopeOfWork,qtmaster.[Address],qtmaster.City,qtmaster.Country,qtmaster.Region,qtmaster.Code,qtmaster.PipelineLeadFromId,
ent.LegalName,qtmaster.B2BDealerContactID,qtmaster.accCostOther1,qtmaster.accCostOther2,qtmaster.accCostOther3,qtmaster.accCostOther4,qtmaster.accCostOther5,qtmaster.accCostOther6,
va.Firstname,va.Surname,ts.Firstname,ts.Surname,sr.Firstname,sr.Surname,vas.StaffPicture,tss.StaffPicture,srs.StaffPicture,qtmaster.ValueAddRepID,qtmaster.TeleSalesRepID,qtmaster.SolutionRepID


INSERT INTO @QuoteList(DocID,[RowCount],SalesRepName,SalesRepImage,SalesRepID,EntityID,EntityName,Status,StatusID,DocDate,TtlQty,TotalExcl,TotalIncl,
Description,AttentionOf,Division,DivisionID,ROE,Revision,CreatedByID,CreatedBy,Currency,ClientPO,QuoteType,DateCreated,
RevisionToDoc,DealerClient,DealerContact,ModifiedBy,MasterAssetID, ContactName, Email,JobNumber,DocNo,isNoteCaptured,QuoteTypeName,OnlineAuthorize,SalesOrderNumber,
QuoteFor,QuoteSource,TotalProfit,TotalGPPerc,AccountNumber,SalesOrderStatus)
select q.DocID,0,q.FirstName +' '+q.Surname,s.StaffPicture,q.SalesRepID,q.EntityID,q.Company,q.DocStatus,q.DocStatusID,
q.DateCompleted,q.TtlQty,q.TotalExcl,q.TotalIncl,q.Descr,q.AttentionOf,q.Value,q.DivisionID,q.ROE,q.Revision,q.CreatedBy,q.CFname +' '+q.CSname,
q.Currency,q.ClientPO,q.QuoteType,q.DateCreated,q.RevisedToDoc,q.DealerClient,q.DealerContact,q.ModifiedBy,q.MasterAssetID, (ISNULL(q.EntFirstName,'') +' '+ ISNULL(q.EntSurname,'')) as ContactName, q.Email,
convert(varchar,q.ProjectID) as JobNumber,q.DocNo,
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
q.AccountNumber,q.SalesOrderStatus
from @QuoteView q
LEFT JOIN Users u on q.SalesRepID = u.UserID
LEFT JOIN Staff s on u.StaffID = s.StaffID

set @Count = (select COUNT(DocID) from @QuoteList)

update @QuoteList
set [RowCount] = @Count


SELECT @ExclTotal = SUM(finres.TotalExcl),@Total = SUM(finres.TotalIncl)
        FROM ( SELECT 
            res.[TotalExcl] AS [TotalExcl],
res.[TotalIncl] AS [TotalIncl]
            FROM     
(SELECT DISTINCT 
                CASE WHEN (q.RevisionToDoc IS NULL) THEN q.[DocID] ELSE q.RevisionToDoc END AS DocID
                FROM @QuoteList AS q ) AS Disq
            OUTER APPLY  
(SELECT TOP (1) q11.[TotalExcl] AS [TotalExcl], q11.[TotalIncl] AS [TotalIncl]
                FROM ( SELECT 
                    q1.[DateCreated] AS [DateCreated], 
                    q1.[TotalExcl] AS [TotalExcl],
q1.[TotalIncl] AS [TotalIncl],
q1.DocID,
q1.RevisionToDoc
                    FROM @QuoteList AS q1
                    WHERE (Disq.DocID = 
(CASE WHEN (q1.RevisionToDoc IS NULL) 
THEN q1.[DocID] ELSE q1.RevisionToDoc END))
                )  AS q11
                ORDER BY q11.[DateCreated] DESC ) AS res
        )  AS finres


select * from @QuoteList q
order by DocID DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO