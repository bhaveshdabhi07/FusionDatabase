SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[sp_API_RPT_SalesPipeLine_Excel]
(
 @Client varchar(MAX) = null
,@QuoteNo varchar(100) = null
,@QuoteStatus varchar(MAX) = null --Comma Seaprated
,@DateCreated datetime = null
,@LastContacted datetime = null
,@MonthCreated varchar(max) = null -- Comma Separated
,@ExpectedOrder varchar(max) = null
,@SalesConsultantname varchar(max) = null
,@Other1 bigint = null
,@LeadFrom varchar(max) = null -- Comma Separated
,@Probability varchar(max) = null -- Comma Seaparated
,@DivisionName varchar(max) = null
,@AccountSalesRepName varchar(max) =null
,@Outcome varchar(Max) = null --Comma Separated
)
as

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

--declare @Client varchar(MAX) 
--declare @QuoteNo varchar(100)
--declare @QuoteStatus varchar(MAX)
--declare @DateCreated datetime
--declare @LastContacted datetime
--declare @MonthCreated varchar(max)
--declare @ExpectedOrder varchar(max)
--declare @SalesConsultant bigint
--declare @Other1 bigint
--declare @LeadFrom varchar(max)
--declare @Probability varchar(max)
--declare @DivisionID bigint =0
--declare @AccountSalesRep bigint =0
--declare @Outcome varchar(Max)

if (ISNULL(@Client,'') = '')
SET @Client = NULL

if (ISNULL(@QuoteNo,'') = '')
Set @QuoteNo = NULL

if (ISNULL(@QuoteStatus,'') = '')
Set @QuoteStatus = NULL

if (ISNULL(@DateCreated,'') = '')
Set @DateCreated = '1900-01-01'

if (ISNULL(@LastContacted,'') = '')
Set @LastContacted = NULL

if (ISNULL(@MonthCreated,'') = '')
Set @MonthCreated = NULL

if (ISNULL(@ExpectedOrder,'') = '')
Set @ExpectedOrder = NULL

if (ISNULL(@SalesConsultantname,'') = '')
Set @SalesConsultantname = NULL

if (ISNULL(@Other1,'') = '')
Set @Other1 = NULL

if (ISNULL(@LeadFrom,'') = '')
Set @LeadFrom = NULL

if (ISNULL(@Probability,'') = '')
Set @Probability = NULL

if (ISNULL(@DivisionName,'') = '')
Set @DivisionName = NULL

if (ISNULL(@AccountSalesRepName,'') = '')
Set @AccountSalesRepName = NULL

if (ISNULL(@Outcome,'') = '')
Set @Outcome = NULL






DECLARE @DivisionID bigint = 0
DECLARE @SalesConsultant bigint
DECLARE @AccountSalesRep bigint

if (ISNULL(@DivisionName,'') <> '')
BEGIN
Set @DivisionID = (Select Top 1 LookupID From Lookup where Class = 'Divisions' AND Value LIKE '%' + @DivisionName + '%')
END

if (ISNULL(@SalesConsultantName,'') <> '')
BEGIN
Set @SalesConsultant = (Select Top 1 StaffID From Staff Where Firstname LIKE '%' + @SalesConsultantname + '%' OR Surname LIKE '%' + @SalesConsultantname + '%')
END

IF (ISNULL(@AccountSalesRepName,'') <> '')
BEGIN
Set @AccountSalesRep =  (Select Top 1 StaffID From Staff Where Firstname LIKE '%' + @AccountSalesRepName + '%' OR Surname LIKE '%' + @AccountSalesRepName + '%')
END

declare @ClientName varchar(MAX)
if(@Client is not null) 
begin
	set @ClientName = CONCAT('%',@Client,'%')
end

drop table if exists #PipeLineReport

SELECT Distinct  
                CEM.DocID, --convert(varchar,CEM.DocID) +  case when isnull(CEM.RevisedToDoc,0) = 0 then '##LatestRev' Else ''END as [DocID],
                left('00000000', 8- len(CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END)) + 
                                convert(varchar,CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END) as [Doc. No.],
                CEM.Descr AS [Description],
                CEM.Revision,
                D.Value as [Division],
                case isnull(CEM.UseEC, 0) When 1 then isnull(EC.AccountNum,EC.EntityContactID) Else isnull(E.Accountnum,E.EntityID) END as [Account],
                case isnull(CEM.UseEC, 0) When 1 then EC.Client ELSE E.Company END as [Client], 
                CASE WHEN ISNULL(CEM.AttentionOF,0) = 0 THEN  EE.Email ELSE ECC.Email END as [Email],
                EAR.Region as [Province],
    Other1.Value as [Other 1],
    Other2.Value as [Other 2],
    Other3.Value as [Other 3],
                Att.[Attn.], 
                Att.[Cell]
                ,isnull(Att.[Tel],E.Switchboard) as [Tel],
                LLF.Value as [Lead From],
                SR.[Sales Consultant],
                ls2.FirstName + ' ' + ls2.Surname as [Ext. Sales Consultant],
                Convert(Varchar, CEM.DateCreated,111) as [Created],
                Convert(Varchar, CEM.PipelineLastDate,111) as [Last Contacted],
                Convert(Varchar, CEM.PipelineNextDate,111) as [Next Contact],
                LPP.Value as [Probability],
                CEM.DocStatus as [Status],
                LLR.Value as [Outcome],

                dbo.fnFormatNumber( isnull(CED.[Rep Cost],0)) AS [Quoted Rep Cost],
                dbo.fnFormatNumber( isnull(CED.[Cost Price],0)) AS [Quoted Cost Price],
                dbo.fnformatNumber(isnull([Quoted Amount Ex.],0) ) as [Quoted Amount Ex.],
dbo.fnFormatNumber(isnull([Quoted Amount Incl.],0)-isnull([Quoted Amount Ex.],0)) AS [Quoted VAT Amount],
                dbo.fnFormatNumber( isnull([Quoted Amount Incl.],0) ) as [Quoted Amount Incl.],
                
                dbo.fnFormatNumber(isnull([Quoted Amount Ex.],0) - isnull(CED.[Cost Price],0))  as [Gross Profit Quoted],
                
                CASE WHEN (isnull([Quoted Amount Ex.],0) - isnull(CED.[Cost Price],0)) = 0 THEN dbo.fnFormatNumber(0.00) 
                                 WHEN isnull(CED.[Cost Price],0) = 0 THEN dbo.fnFormatNumber(0.00)
                                ELSE
                                     dbo.fnFormatNumber(((isnull([Quoted Amount Ex.],0) - isnull(CED.[Cost Price],0)) / isnull(CED.[Cost Price],0)) * 100) END as [% Gross Profit Quoted],

                dbo.fnFormatNumber( isnull(DD.[Rep Cost],0)) AS [Accepted Rep Cost],
                dbo.fnFormatNumber( isnull(DD.[Cost Price],0)) AS [Accepted Cost Price],
                dbo.fnFormatNumber(isnull([Accepted Amount Ex.],0)) as  [Accepted Amount Ex.],
                dbo.fnFormatNumber(isnull([Accepted Amount Incl.],0) ) as [Accepted Amount Incl.],
                
                dbo.fnFormatNumber(isnull([Accepted Amount Ex.],0) - isnull(DD.[Cost Price],0))  as [Gross Profit Accepted],
                
                CASE WHEN (isnull(DD.[Cost Price],0)) = 0 THEN dbo.fnFormatNumber(0.00) ELSE
                dbo.fnFormatNumber((isnull((isnull([Accepted Amount Ex.],0) - isnull(DD.[Cost Price],0)) / DD.[Cost Price],0)) * 100) END as [% Gross Profit Accepted],
                
                Convert(Varchar,datepart(m,expectedOrder)) + '/'  + Convert(Varchar,YEAR(expectedOrder)) as [Expected Order],
                (SELECT TOP 1 Activity FROM vwLastActivity WHERE EntityID = (case isnull(CEM.UseEC, 0) When 1 then EC.EntityID Else E.EntityID END) ORDER BY [Date] DESC) as [Last Activity]

/*
cast(isnull([Quoted Amount Ex.],0)  * isnull(CEM.ROE,0) as money) as [Quoted Amount Ex.],

cast(isnull([Quoted Amount Incl.],0) * isnull(CEM.ROE,0) as 
money) as [Quoted Amount Incl.],

cast(isnull([Accepted Amount Ex.],0) * isnull(CEM.ROE,0) as money) [Accepted Amount Ex.],

cast(isnull([Accepted Amount Incl.],0) * isnull(CEM.ROE,0) as money) as [Accepted Amount Incl.]
*/
into #PipeLineReport

FROM Cost_Estimate_Master CEM WITH(NOLOCK)
LEFT JOIN Lookup D WITH(NOLOCK)  
                ON CEM.DivisionID = D.LookupID
LEFT JOIN (SELECT Company, EntityID, salesconsid, AccountNum, Email,Switchboard FROM Entity WITH(NOLOCK)) E 
                ON CEM.Entityid = E.Entityid AND isnull(CEM.UseEC,0) = 0
LEFT JOIN (SELECT EntityID, Max(EntityAddressID) as [EntityAddressID] FROM EntityAddress WITH(NOLOCK) where AddressType like '%physical%' Group by Entityid ) EA 
                ON CEM.Entityid = EA.EntityID
LEFT JOIN (SELECT EntityAddressID, Region FROM EntityAddress WITH(NOLOCK)) EAR ON EA.EntityAddressID = EAR.EntityAddressID
LEFT JOIN (SELECT isnull(Firstname,'') + ' ' + isnull(surname,'') as [Client], Email, EntityContactID,SalesConsID, AccountNum, EntityID FROM EntityContact WITH(NOLOCK)) EC 
                ON CEM.Entityid = EC.EntityContactid AND isnull(CEM.UseEC,0) = 1
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(surname,'') as [Created By], UserID From Users WITH(NOLOCK)) U 
                ON CEM.CreatedBy = U.UserID
LEFT JOIN (SELECT DocID, Sum(CostPriceEx * Qty ) as [Est. Cost], SUM(CED.BufferPrice) AS [Rep Cost], SUM(CED.CostPriceEx * Qty) AS [Cost Price], sum(PriceEx * qty * ((100 - isnull(discperc,0)) /100)) as [Quoted Amount Ex.],sum((PriceEx * qty * ((100 - isnull(discperc,0)) /100)) * (TAX /100 + 1)) as [Quoted Amount Incl.] FROM Cost_Estimate_Detail CED WITH(NOLOCK) WHERE isnull(componentOfLineID,0) = 0    Group By DocID) CED 
                ON CEM.DocID = CED.DocID
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(surname,'') as [Sales Consultant], UserID From Users WITH(NOLOCK)) SR 
                ON CEM.SalesRepID = SR.UserID
LEFT JOIN (SELECT Entitycontactid, isnull(firstname,'') + ' ' + isnull(Surname,'') as [Attn.], Email,Cell as [Cell],Phone1 as [Tel] FROM  EntityContact WITH(NOLOCK)) Att
                on Att.EntityContactid = CEM.AttentionOf
LEFT JOIN (select StaffID, Firstname, Surname from Staff) ls2 
                on ls2.StaffID = E.salesconsid
LEFT JOIN EntityGroup g WITH(NOLOCK) 
                on g.EntityID = E.EntityID
LEFT JOIN Lookup LPS WITH(NOLOCK) 
                ON LPS.Lookupid = CEM.PipelineStatus --CASE WHEN isnull(CEM.Revision,0) > 0 then (SELECT PipelineStatus FROM Cost_Estimate_Master Where DocID = CEM.PreviousDocID) ELSE CEM.PipelineStatus END 
LEFT JOIN (SELECT * FROM Lookup WITH(NOLOCK) where class = 'PipelineProbability') LPP 
                ON CEM.PipelineProbability = LPP.Lookupid
LEFT JOIN (SELECT * FROM Lookup WITH(NOLOCK) where class = 'LeadFrom') LLF 
                ON CEM.PipelineLeadFromId = LLF.Lookupid
LEFT JOIN (SELECT * FROM Lookup WITH(NOLOCK) where class = 'SalesRejectionReason') LLR 
                ON CEM.PipelineReasonID = LLR.Lookupid
LEFT JOIN (SELECT EntityContactID, Email FROM EntityContact) ECC 
                ON ECC.EntityCOntactID = CEM.AttentionOF
LEFT JOIN (SELECT EntityID, Email FROM Entity) EE 
                ON EE.EntityID = CEM.EntityID

LEFT JOIN (

                                SELECT 
                                                MAX(DM.CEDOCID) as [CEDocID], 
                                                MAX(DM.DocID) as [DocID], 
                                                Sum(CostPriceEx * Qty ) as [Est. Cost], 
                                                SUM(DD.BufferPrice) AS [Rep Cost], 
                                                SUM(DD.CostPriceEx * Qty) AS [Cost Price], 
                                                sum(DD.PriceEx * qty * ((100 - isnull(discperc,0)) /100)) as [Accepted Amount Ex.], 
                                                sum((PriceEx * qty * ((100 - isnull(discperc,0)) /100)) * (TAX /100 + 1))  as [Accepted Amount Incl.] 
                                FROM DEBTOR_DETAIL  DD 
                                LEFT JOIN (SELECT DocID, DocStatus, DateCompleted,CEDOCID FROM DEBTOR_MASTER WHERE DocStatus <> 'Rejected' and DocType in ('Quote', 'Sales Order')) DM 
                                                ON DD.DocID = DM.DocID
        LEFT JOIN (SELECT DocID, StockID, max(GroupName) as [GroupName] FROM Cost_Estimate_Detail Group By StockID, DocID) CED 
                                                ON DD.StockID = CED.StockID AND DM.CEDocID = CED.DocID 
                                WHERE DD.StockId > 0  
                                                AND isnull(DD.ComponentOfLineID,0) = 0
                                GROUP BY (DM.CEDOCID)
                                
            ) DD 
                ON CEM.DocID = DD.CEDocID
LEFT JOIN (SELECT DocID, StockID FROM COST_ESTIMATE_DETAIL WITH(NOLOCK)) CEDS 
                ON CEM.DocID = CEDS.DocID
LEFT JOIN (SELECT DocID, StockID FROM DEBTOR_DETAIL WITH(NOLOCK)) DDS 
                ON DD.DocID = DDS.DocID
LEFT JOIN (SELECT StockID, StockType FROM AccStock WITH(NOLOCK)) CSTK  
                ON CEDS.StockID = CStk.StockID
LEFT JOIN (SELECT StockID, StockType FROM AccStock WITH(NOLOCK)) DSTK  
                ON DDS.StockID = DStk.StockID
LEFT JOIN Lookup AS Other1 
        ON Other1.LookupID = CEM.accCostOther1
LEFT JOIN Lookup AS Other2 
        ON Other2.LookupID = CEM.accCostOther2
LEFT JOIN Lookup AS Other3
        ON Other3.LookupID = CEM.accCostOther3        

		
where

(isnull(CEM.RevisedtoDoc,0) = 0) AND 
((@DivisionID=0) OR (CEM.DivisionID = @DivisionID)) AND
((ISNULL(@Client,'') = '') OR ((E.[Company] like @ClientName OR Att.[Attn.] Like @ClientName OR E.[AccountNum] Like @ClientName ) ) ) AND
((ISNULL(@SalesConsultant,0) = 0) OR (ls2.StaffID = @SalesConsultant)) AND
((ISNULL(@QuoteNo,'') = '') OR (((CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END) like CONCAT('%',@QuoteNo,'%') ))) AND 
((ISNULL(@Probability,'') = '') OR (CEM.PipelineProbability IN (select [value] from fn_list_to_column(@Probability,',')) )) AND
((ISNULL(@LeadFrom,'') = '') OR (CEM.PipelineLeadFromId IN (select [value] from fn_list_to_column(@LeadFrom,','))  )) AND
((ISNULL(@QuoteStatus,'') = '') OR (CEM.PipelineReasonID IN (select [value] from fn_list_to_column(@QuoteStatus,',')) ) ) AND
((ISNULL(@Outcome,'') = '') OR (CEM.DocStatus IN (select [value] from fn_list_to_column(@Outcome,',')) )) AND 
((ISNULL(@MonthCreated,'') = '') OR ((month(CEM.DateCreated) in (select [value] from fn_list_to_column(@MonthCreated,',')) ) AND (year(CEM.DateCreated) = year(getDate())) )) AND
((ISNULL(@LastContacted,'') = '') OR (datediff(DAY,CEM.PipelineLastDate,@LastContacted) = 0 ))  AND
((ISNULL(@Other1,0) = 0) OR (Other1.LookupID = @Other1)) AND 
((ISNULL(@ExpectedOrder,'') = '') OR ( (month(CEM.expectedOrder) = @ExpectedOrder ) AND (year(CEM.expectedOrder) = year(getDate())) ) )
--{order}


insert into #PipeLineReport([DocID],[Doc. No.],[Description]) 
select [CreatingID],[CallDate],CONCAT('Log:',[CallDescription]) from [CallLog] cl
inner join ProcessFlowLink PF on pf.createdID = cl.CallLogID
inner join #PipeLineReport PLR on PLR.DocID = PF.creatingID

select * from #PipeLineReport order by DocId
GO