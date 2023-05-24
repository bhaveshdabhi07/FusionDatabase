SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
-- cv_rpt_api_outstanding_custom
-- Oct 15 2022  Mrugendra (Yogesh) Bhure
-- Please replace {date} and {divisionid} placeholders to run. DivisionId is expected to be a comma separated list. 
-- {divisionid} placeholder is at one more place on line #125

CREATE PROCEDURE [dbo].[SP_Custom_PPLE_Outstanding]
(
	@date datetime,
	@Division int
)
AS


--declare @date  datetime= '2022-12-01'
--declare @div varchar(MAX)=  '23486'
DECLARE @div varchar(max) = Convert(varchar,@Division)

IF (ISNULL(@div,0) = 0)
BEGIN
SET @div = (Select STUFF((Select ',' + L.LookupID From Lookup L where L.Class = 'Divisions' FOR XML PATH('')),1,1,''))
END

declare @monthNames nvarchar(MAX)=''
declare @monthNamesPD nvarchar(MAX)=''

--create temp table
Drop table if exists #tblCustomOutstanding

create table #tblCustomOutstanding(
	DocId bigint,
	LineID bigint,
	AccountNum varchar(100),
	Staff varchar(100),
	Region varchar(255),
	DateCreated DateTime,
	StockDescription varchar(MAX),
	[Qty] float,
	[Unit Price] money,
	SubTotal money,
	Outstanding money,
	[Payroll Deduction] datetime,
	[Paid] money,
	[Deduction Month] varchar(8),
	[Deduction Month PD] varchar(11)	
)
-- Collect qualified records into temp table
insert into #tblCustomOutstanding
SELECT
DM.DocID,
	Dd.LineID,		
  E.AccountNum,	
  e.Company as Staff,
  Dm.Region,
  DM.DateCompleted As [Inv Date],
  DD.StockDescription,
  Dd.Qty,
  Dd.PriceEx as [Unit Price],
  Subtotal.Val as SubTotal  ,
  [Outstanding],
  [Payroll Deduction],
  PaymentPortion,
  PayMonth,
  concat('PD-',PayMonth)
  FROM 
  [DEBTOR_DETAIL] DD 
  CROSS APPLY (select DD.PriceEx * DD.Qty * (1 - isnull(DD.Discperc,0) / 100) *  (isnull(DD.HandlingFeePerc,0) /100 + 1)  * (isnull(DD.Tax,0) /100 + 1)) as SUBTOTAL(val) 
   JOIN [DEBTOR_MASTER] DM ON
  Dm.DocID=DD.DocID 
  LEFT JOIN (SELECT EntityID, IsSupplier,  CASE WHEN isnull(Accountnum,'') ='' THEN Convert(varchar,EntityID) ELSE Accountnum END as [AccountNum], Company,SalesConsID FROM Entity) E
			ON DM.EntityID = E.EntityID
	-- Get Payments by DocID (Not breaking payments by line item), perhaps going forward.		
	LEFT JOIN 
	(
			SELECT  Max(M.DateCompleted)  as [Payroll Deduction], sum(isnull(P.PaymentPortion,0) + isnull(PRefund.PaymentPortion,0)) as [PaymentPortion],
			format(DateCompleted,'MMM-yyyy') as PayMonth, Concat('PD-',format(DateCompleted,'MMM-yyyy')) as PayMonth2 ,P.InvoiceDocID 
			FROM DEBTOR_MASTER M 
	        LEFT JOIN (SELECT PaymentPortion, InvoiceDocID, PaymentDocID,SettlementDiscount, EntityID FROM DEBTOR_PAYMENT) P
	        ON M.DocID  = P.PaymentDocID
			LEFT JOIN (SELECT PaymentPortion, InvoiceDocID, PaymentDocID,SettlementDiscount, EntityID FROM DEBTOR_PAYMENT) PRefund
	        ON M.DocID  = PRefund.InvoiceDocID --Payment allocated to payment!
	        WHERE DocType = 'Payment Receipt' AND DocStatus = 'Completed' AND P.InvoiceDocID is not null  AND DateCompleted < @Date   
	        GROUP By P.InvoiceDocID,format(DateCompleted,'MMM-yyyy')
	) DP ON Dm.DocID = DP.InvoiceDocId  	
	-- Calculate oustanding by invoice.
	left join (

SELECT (	cast(dbo.fnFormatNumber((isnull(totalincl,0)  / isnull(DM.ROE,1))) as money)
						- cast(dbo.fnFormatNumber((isnull(DP.Paid,0)/ isnull([TotalRCs],1))) as money)
						- cast(dbo.fnFormatNumber(((isnull(TotalCredit,0)) + (isnull(CrdAllocated,0)/isnull([TotalRCs],1)) + (isnull(DP.[Discounted],0) / isnull([TotalRCs],1) ) + (isnull(LAD.TRnAllocated,0) / isnull([TotalRCs],1)))) as money)) as [Outstanding],
	Dm.docId
	FROM DEBTOR_MASTER DM
	LEFT JOIN (SELECT DocID,  Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl], isnull(ReportCategoryID,0) as [ReportCategoryID] FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 AND ISNULL(StockID,0) <> 0 AND  isnull(qty,0) * isnull(PriceEx,0) <> 0 group by docid, isnull(ReportCategoryID,0)) DD
	ON DD.DocID = DM.DocID
	LEFT JOIN (SELECT   DocID, Count([RCIDs]) as [TotalRCs] FROM /*This is used to split credit notes and payment receipts across an invoice that has multiple report categories*/
				(SELECT isnull(ReportCategoryID,0) as [RCIDs], DocID FROM DEBTOR_DETAIL WHERE ISNULL(StockID,0) <> 0 AND  isnull(qty,0) * isnull(PriceEx,0) <> 0 AND isnull(ComponentOfLineID,0) = 0 Group By DocID,isnull(ReportCategoryID,0)) A
				GROUP BY DocID
				) RC
	ON DM.DocID = RC.DocID
	LEFT JOIN (SELECT EntityID, AlternateCompanyID, Company FROM Entity) E
	ON DM.EntityID = E.EntityID
	LEFT JOIN (SELECT sum(isnull(P.PaymentPortion,0) + isnull(PRefund.PaymentPortion,0)) as [Paid],sum(isnull(P.SettlementDiscount,0) + isnull(PRefund.SettlementDiscount,0)) as [Discounted] ,P.InvoiceDocID FROM DEBTOR_MASTER M 
	        LEFT JOIN (SELECT PaymentPortion, InvoiceDocID, PaymentDocID,SettlementDiscount, EntityID FROM DEBTOR_PAYMENT) P
	        ON M.DocID  = P.PaymentDocID
			LEFT JOIN (SELECT PaymentPortion, InvoiceDocID, PaymentDocID,SettlementDiscount, EntityID FROM DEBTOR_PAYMENT) PRefund
	        ON M.DocID  = PRefund.InvoiceDocID --Payment allocated to payment!
	       WHERE DocType = 'Payment Receipt' AND DocStatus = 'Completed' AND P.InvoiceDocID is not null  AND DateCompleted < @Date   
	       GROUP By P.InvoiceDocID) DP
	ON Dm.DocID = DP.InvoiceDocId  
	LEFT JOIN (SELECT PreviousDocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(D.Tax,0) /100 + 1) ) / isnull(M.ROE,1) as [TotalCredit], D.ReportCategoryID FROM DEBTOR_MASTER M
		  LEFT JOIN (SELECT DocID, PriceEx, Qty,DiscPerc, Tax,HandlingFeePerc, ReportCategoryID FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0) D
		ON M.DocID = D.DocID
		WHERE DocType = 'Credit Note'  AND DocStatus = 'Completed'  AND DateCompleted < @Date 
		Group by PreviousDocID, M.ROE, D.ReportCategoryID) DM2
	ON Dm.DocID = DM2.PreviousDocID AND isnull(DD.ReportCategoryID,0) = isnull(DM2.ReportCategoryID,0)
	LEFT JOIN (SELECT sum(isnull(PaymentPortion,0))  as [CrdAllocated] ,InvoiceDocID FROM DEBTOR_MASTER M 
	        LEFT JOIN (SELECT PaymentPortion, InvoiceDocID, PaymentDocID FROM DEBTOR_PAYMENT) P
	        ON M.DocID  = P.PaymentDocID
	       WHERE  DocType = 'Credit Note'  AND InvoiceDocID is not null AND DateCompleted < @Date  AND isnull(M.PreviousDocID,0) = 0
	       GROUP By InvoiceDocID, M.ROE) CrdDP
	ON Dm.DocID = CrdDP.InvoiceDocId
	LEFT JOIN (SELECT sum( isnull(Credit,0) - isnull(Debit,0)) as [TrnAllocated], InvoiceDocID, Entityid FROM LEDGER_ADJUST_DETAIL LAD 
				LEFT JOIN (SELECT DocID, IsComplete FROM LEDGER_ADJUST_MASTER) LAM ON LAD.DocID = LAM.DocID 
				WHERE   isnull(LAD.InvoiceDocID, 0) <> 0  AND LAM.IsComplete = 1
				 GROUP BY LAD.InvoiceDocID,Entityid ) LAD
	ON DM.DocID = LAD.InvoiceDocID AND DM.EntityID = LAD.Entityid 
	LEFT JOIN (SELECT ProjectID, ProjectName  From Projects) P
	ON DM.ProjectID = P.ProjectID
	LEFT JOIN (SELECT DivisionID, Prefix from AccDocumentSetup ) DS 
	ON DM.DivisionID = DS.DivisionID
	LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
	ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
	WHERE DocType in ('Invoice') AND DocStatus = 'Completed' AND DateCompleted < @Date 
	-- AND isnull(DM.UseEC,0) = @UseEc	
	AND DM.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01')	
	AND(	cast(dbo.fnFormatNumber((isnull(totalincl,0)  / isnull(DM.ROE,1))) as money)
						- cast(dbo.fnFormatNumber((isnull(DP.Paid,0)/ isnull([TotalRCs],1))) as money)
						- cast(dbo.fnFormatNumber(((isnull(TotalCredit,0)) + (isnull(CrdAllocated,0)/isnull([TotalRCs],1)) + (isnull(DP.[Discounted],0) / isnull([TotalRCs],1) ) + (isnull(LAD.TRnAllocated,0) / isnull([TotalRCs],1)))) as money))
						<> 0) as cb on DM.DocId = cb.DocID

	WHERE DocType in ('Invoice') AND DocStatus = 'Completed' AND DateCompleted < @Date  AND ( @div = '0' OR DM.DivisionID in (@div) )	
	AND isnull(ComponentOfLineID,0) = 0 AND ISNULL(StockID,0) <> 0
	AND (cb.Outstanding is not null)

--create list of dynamic columns  based on payment allocation
SELECT @monthNames += QuoteName([Deduction Month]) +',' from (select [Deduction Month], Year([Payroll Deduction]) Y,Month([Payroll Deduction]) M from #tblCustomOutstanding  group by [Deduction Month], Year([Payroll Deduction]),Month([Payroll Deduction])) cte where [Deduction Month] is not null order by Y,M 
SELECT @monthNamesPD += QuoteName(concat('PD-',[Deduction Month])) +',' from (select [Deduction Month], Year([Payroll Deduction]) Y,Month([Payroll Deduction]) M from #tblCustomOutstanding  group by [Deduction Month], Year([Payroll Deduction]),Month([Payroll Deduction])) cte where [Deduction Month] is not null order by Y,M 

SET @monthNames = LEFT( @monthNames, LEN(@monthNames) - 1)
SET @monthNamesPD = LEFT( @monthNamesPD, LEN(@monthNamesPD) - 1)

declare @sql nvarchar(MAX)
declare @sql_select nvarchar(MAX)='SELECT AccountNum as AccountNumber, Staff, Region, Datecreated as [Inv Date], StockDescription as [Stock Item], qty as [QTY],[Unit Price] as UnitPrice,outstanding as [Outstanding],'

-- create aggregates base query to group records by docid,lineid
SELECT @sql_select += CONCAT( 'MAX(', QUOTENAME(concat('PD-',[Deduction Month])),') '
, '', '[Payment Allocation]',','
,CONCAT( 'MAX(', QUOTENAME(concat('',[Deduction Month])),') '
, '', QUOTENAME(concat('',[Deduction Month])),','))
 from (select [Deduction Month], Year([Payroll Deduction]) Y,Month([Payroll Deduction]) M from #tblCustomOutstanding  group by [Deduction Month], Year([Payroll Deduction]),Month([Payroll Deduction])) cte where [Deduction Month] is not null order by Y,M

SET @sql_select = LEFT( @sql_select, LEN(@sql_select) - 1) 

set @sql_select = @sql_select + ' from (' +
'select * From
(
	select DocID,AccountNum, Staff, Region, Datecreated, StockDescription, qty,[Unit Price],outstanding,Paid,[Deduction Month],[Payroll Deduction], [Deduction Month PD]  From #tblCustomOutstanding
) as X
PIVOT(
	MAX(Paid)
	FOR [Deduction Month] IN (' + @monthNames +')	
) as PT
PIVOT(
	MIN([Payroll Deduction])
	FOR [Deduction Month PD] IN (' + @monthNamesPD +')	
) as PT2) as q1 group by DocID,AccountNum, Staff, Region, Datecreated, StockDescription, qty,[Unit Price],outstanding'

--print @sql_select

execute sp_executesql @sql_select 
GO