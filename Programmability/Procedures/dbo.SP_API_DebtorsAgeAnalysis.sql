SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_API_DebtorsAgeAnalysis] (@Date as datetime,@GroupByHoldingCo as bit) AS


--Created by		:	Hal Fynn
--Created date		:	2019/01/15 22:50
--Last modified by	:	Hal Fynn
--Last modified		:	2019/01/15 22:50

DECLARE @IsSupplier as bit
DECLARE @UsePeriodic as bit 
Set @IsSupplier = 0
Set @UsePeriodic =  (SELECT top 1 isnull(selected,0) FROM CRMSetup where [Description] like 'GenAccSettings' AND [Variable] Like 'UsePeriodicAgeing')

SELECT  
	'EN' + convert(varchar,E.EntityID) + '#' + ISNULL(Currency, 'R') as [ID],
	E.Account,
	E.Company as [Client],
	[AccContact] as [Contact],
	E.Switchboard as [Phone], 
	E.Email,
	ll.value as [Account Status], 
	LEC.Value as [Category],
	EA.[Postal Address], 
	EA.City, 
	EA.Region, 
	EA.Country, 
	EA.Code as [Post Code],
	Ssolrep.SalesRep As [Solutions Rep.],
	convert(varchar,cast(isnull(E.CreditLimit,0) as money),1) as [Credit Limit],
	Currency, 
    CONVERT(VARCHAR,Sum(isnull([Current],0)),1) as [Current], 
    CONVERT(VARCHAR,sum(isnull([30days],0)),1) as [30 Days], 
    CONVERT(VARCHAR,Sum(isnull([60days],0)),1) as [60 Days], 
    CONVERT(VARCHAR,sum(isnull([90days],0)),1) as [90 Days], 
    CONVERT(VARCHAR,sum(isnull([120days],0)),1) as [120+ Days], 
    CONVERT(VARCHAR,Sum(isnull([Current],0)) + sum(isnull([30days],0)) + Sum(isnull([60days],0)) + sum(isnull([90days],0)) + sum(isnull([120days],0)),1) as [Outstanding Balance]

FROM (
		SELECT Entityid, DivisionID, Currency,
		CASE WHEN @UsePeriodic = 1 THEN
			Case When DateDiff(Month,DateCompleted,@Date) <= 0  then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY) End 
		ELSE
			Case When DateCompleted >= dateadd(d,-30,@Date)  then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY) End 
		END as [Current],
		CASE WHEN @UsePeriodic = 1 THEN
			Case When DateDiff(Month,DateCompleted,@Date) = 1  then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY) End 
		ELSE
			Case When DateCompleted Between dateadd(d,-60,@Date) And dateadd(d,-30,@Date) then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY) End 
		END as [30Days], 
		CASE WHEN @UsePeriodic = 1 THEN
			Case When DateDiff(Month,DateCompleted,@Date) = 2  then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY) End 
		ELSE
			Case When DateCompleted Between dateadd(d,-90,@Date) And dateadd(d,-60,@Date) then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY) End
		END as [60Days], 
		CASE WHEN @UsePeriodic = 1 THEN
			Case When DateDiff(Month,DateCompleted,@Date) = 3  then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY) End 
		ELSE	
			Case When DateCompleted Between dateadd(d,-120,@Date) And dateadd(d,-90,@Date) then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY) End 
		END as [90Days],
		CASE WHEN @UsePeriodic = 1 THEN
			Case When DateDiff(Month,DateCompleted,@Date) >=4  then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY) End 
		ELSE
			Case When DateCompleted < dateadd(d,-120,@Date) then CAST(DBO.fnFormatNumber(Totalincl) AS MONEY)  End 
		END as [120Days] 	
		FROM (
			--Invoices
			SELECT DM.DocID, DM.DocType, isnull(DM.Entityid,0) As [EntityID] , 
			TotalIncl / isnull(DM.ROE,1) as [TotalIncl], 
			DateCompleted,DivisionID,ROE,Currency
			FROM DEBTOR_MASTER DM
			LEFT JOIN (SELECT DocID,  Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1))  as [TotalIncl] FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 Group by docid) DD
			ON DM.DocID = DD.DocID
			LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID FROM Entity) E
			ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
			ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
			LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
			ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
			WHERE DocType in ('Invoice','Supplier Invoice') And DocStatus = 'Completed' 
			AND DM.DateCompleted <@Date 
			AND DM.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01')
            
			UNION ALL

			--Inter-Account Transfers
			SELECT LAM.DocID, CASE WHEN isnull(LAM.IsInterAccountTransfer,0) = 1 THEN 'Inter-Account Transfer' WHEN isnull(LAM.IsInterLedgerTransfer,0) = 1 THEN 'Inter-Ledger Transfer' END as [Doc. Type],
			isnull(LAD.EntityID,0),
			(isnull(Debit,0) - isnull(Credit,0)) / isnull(LAM.ROE,1),isnull(DM.DateCompleted,LAD.AdjustDate), LAD.DivisionID,isnull(LAM.ROE,1) as [ROE], 
			isnull(LAM.Currency,'') as [Currency]
			FROM LEDGER_ADJUST_MASTER LAM
			LEFT JOIN (SELECT * FROM LEDGER_ADJUST_DETAIL) LAD 
			ON LAM.DocID= LAD.DocID
			LEFT JOIN (SELECT EntityID,AccountNum, Company, IsSupplier, EntityCategoryID, SalesConsID FROM Entity) E
			ON LAD.EntityID = E.EntityID
			LEFT JOIN (SELECT DocID, DateCompleted FROM DEBTOR_MASTER) DM
			ON LAD.InvoiceDocID = DM.DocID
			WHERE isnull(LAD.EntityID,0) <> 0
			AND isnull(E.IsSupplier,0)  = 0
			AND isnull(LAM.IsComplete,0) = 1
			AND LAD.AdjustDate <@Date 

			Union all
        
			--Allocated Credit Notes
			SELECT DM.DocID, DM.DocType, isnull(DM.Entityid,0) As [EntityID] , 
			(-1) *  (TotalIncl / isnull(DM.ROE,1)) as [TotalIncl], 
			Case WHEN PrevCompleted is null then DM.DateCompleted Else PrevCompleted END as [DateCompleted],DivisionID,
			DM.ROE,DM.Currency
			FROM DEBTOR_MASTER DM
			LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl] FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 group by docid) DD
			ON DM.DocID = DD.DocID
			LEFT JOIN (SELECT DocID, DateCompleted as [PrevCompleted] FROM DEBTOR_MASTER ) DM2
			ON DM.PreviousDocid = Dm2.DocID
			LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
			ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
			LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
			ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
			WHERE DocType in ('Credit Note', 'Supplier Credit Note') 
			And DocStatus = 'Completed' 
			--and isnull(DM.Previousdocid,0) <> 0
			And DM.DateCompleted <@date 
			AND DM.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01')

    		UNION ALL 

			--Un-Allocated Credit Notes
			SELECT  DM.DocID, DM.DocType, isnull(DM.Entityid,0) As [EntityID] , 
			CASE WHEN DMi.DocID = DM.DocID THEN  1 ELSE -1 END *   isnull(Allocated,0) / isnull(DM.ROE,1) as [TotalIncl],
			DMI.DateCompleted as [DateCompleted],
			DivisionID,
			DM.ROE,DM.Currency
			FROM DEBTOR_MASTER DM
			LEFT JOIN (SELECT DocID,Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl] FROM DEBTOR_DETAIL where isnull(ComponentOfLineID,0) = 0 group by docid) DD
			ON DM.DocID = DD.DocID
			LEFT JOIN (SELECT Entityid, Accountnum,Company,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
			ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
			ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
			LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
			ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
			LEFT JOIN (SELECT  PaymentDocID, sum(PaymentPortion) as [Allocated], InvoiceDocID  FROM DEBTOR_PAYMENT /*WHERE InvoiceDoCID > 0*/ group by PaymentDocID, InvoiceDocID) DP
			ON DM.DocID = DP.PaymentDocID 
			LEFT JOIN (SELECT DocID, DateCompleted FROM DEBTOR_MASTER ) DMI
			ON DMI.DocID = DP.InvoiceDocID  OR DMI.DocID = DM.DocID  -- Join on original credit note to counteract initial allocation date
			WHERE DocType in ('Credit Note','Supplier Credit Note') 
			And DocStatus = 'Completed' 
			and isnull(DM.Previousdocid,0) = 0
			and DM.DateCompleted < @Date  
			AND DM.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01')
			AND DMI.DocID is not null 
						
		
			
			Union all

			--Payments
			SELECT DM.PaymentDocID, 'Payment Receipt', isnull(DM.Entityid,0) As [EntityID] , 
			(-1) * (isnull(PaymentPortion,0) + isnull(SettlementDiscount,0) /*/ isnull(DM3.ROE,1)*/ ) as [TotalIncl], 
			Case WHEN PrevCompleted is null then DM3.DateCompleted Else PrevCompleted END as [DateCompleted], DM3.DivisionID,
			DM3.ROE,DM3.Currency
			FROM DEBTOR_PAYMENT DM
			LEFT JOIN (SELECT DocID, DateCompleted as [PrevCompleted],DivisionID FROM DEBTOR_MASTER ) DM2
			ON DM.InvoiceDocID = Dm2.DocID
			LEFT JOIN (SELECT DocID, DateCompleted,DocType,EntityID,UseEC,DivisionID,ROE,Currency,Period FROM DEBTOR_MASTER) DM3
			ON DM.PaymentDocID = DM3.DocID
			LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
			ON DM3.EntityID = EC.EntityContactID AND isnull(DM3.UseEC,0) = 1
			LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
			ON DM3.Entityid = AOB.EntityID AND isnull(DM3.UseEC,0) = isnull(AOB.UseEC,0) AND DM3.DivisionID = AOB.DivID
			where InvoiceDocID <> -1 and dm3.doctype in ('Payment Receipt', 'Supplier Payment')
			and dm3.datecompleted < @date  
			AND DM3.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01') 

			Union all


			-- 120 Day OB Payments
			SELECT  OB.EntityID, 'Opening Balance',
			isnull(OB.EntityID,0) as [ID],
			-CASE when isnull(-1 * Amt120,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt120,0) 
			ELSE	
				CASE WHEN isnull(-1 * Amt120,0) > isnull(Paid,0) AND isnull(Paid,0) > 0 THEN isnull(Paid,0) END
			END as [TotalIncl],
			dateadd(d,-120,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date   AND DMi.DocType in ('Payment Receipt', 'Credit Note') AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID, isSupplier FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-120,datecreated) < @Date

			UNION ALL

			-- 90 Day OB Payments
			SELECT  OB.EntityID, 'Opening Balance',
			isnull(OB.EntityID,0) as [ID],
			-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt90,0) 
			ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0)  > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0) END
			END as [TotalIncl],
			dateadd(d,-90,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date  AND DMi.DocType in ('Payment Receipt', 'Credit Note')  AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID, IsSupplier FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-90,datecreated) < @Date

			UNION ALL

			-- 60 Day OB Payments
			SELECT  OB.EntityID, 'Opening Balance',
			isnull(OB.EntityID,0) as [ID],
			-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt60,0) 
			ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) END
			END as [TotalIncl],
			dateadd(d,-60,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date  AND DMi.DocType in ('Payment Receipt', 'Credit Note')  AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID,  IsSupplier  FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-60,datecreated) < @Date

			UNION ALL

			-- 30 Day OB Payments
			SELECT  OB.EntityID, 'Opening Balance',
			isnull(OB.EntityID,0) as [ID],
			-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt30,0) 
			ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) - isnull(-1 * Amt60,0) END
			END as [TotalIncl],
			dateadd(d,-30,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date  AND DMi.DocType in ('Payment Receipt', 'Credit Note')  AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID,  IsSupplier FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-30,datecreated) < @Date

			UNION ALL

			-- Current OB Payments
			SELECT  OB.EntityID,'Opening Balance',
			isnull(OB.EntityID,0) as [ID],
			-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) + isnull(-1 * AmtCurrent,0) <= isnull(Paid,0) THEN  isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) - isnull(-1 * Amt60,0) - isnull(-1 * Amt30,0)
			ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) + isnull(-1 * AmtCurrent,0) > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0)  + isnull(-1 * Amt30,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) - isnull(-1 * Amt60,0) - isnull(-1 * Amt30,0) END
			END as [TotalIncl],
			dateadd(d,-0,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date AND DMi.DocType in ('Payment Receipt', 'Credit Note')  AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID,  IsSupplier  FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-0,datecreated) < @Date
			
			UNION ALL

			-- Negative OB Payments
			SELECT  PaymentDocID, 'Opening Balance',
			isnull(OB.EntityID,0) as [ID],
			- isnull(Paid,0) as [TotalIncl],
			dateadd(d,-0,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid], DPi.PaymentDocID FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date AND DMi.DocType in ('Payment Receipt', 'Credit Note')   Group by Entityid, DPi.PaymentDocID) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID, IsSupplier FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) < 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-0,datecreated) < @Date
	
			UNION ALL
			
			--OB Settlement discounts
			SELECT DM.PaymentDocID, 'OB Settlement Discount', isnull(DM.Entityid,0) As [EntityID] , 
			(-1) * isnull(SettlementDiscount,0)  as [TotalIncl], 
			DM3.DateCompleted, DM3.DivisionID,
			DM3.ROE,DM3.Currency
			FROM DEBTOR_PAYMENT DM
			LEFT JOIN (SELECT DocID, DateCompleted,DocType,EntityID,UseEC,DivisionID,ROE,Currency,Period FROM DEBTOR_MASTER) DM3
			ON DM.PaymentDocID = DM3.DocID
			LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
			ON DM3.Entityid = AOB.EntityID AND isnull(DM3.UseEC,0) = isnull(AOB.UseEC,0) AND DM3.DivisionID = AOB.DivID
			where InvoiceDocID = -1 and dm3.doctype in ('Payment Receipt', 'Supplier Payment')
			and dm3.datecompleted < @date  
			AND DM3.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01') 
	
			UNION ALL
			
			--Opening balances 
			SELECT  OB.EntityID, 'Opening Balance',
			isnull(DM.EntityID,0) as [ID],
			OB.TotalIncl,
			OB.[DateCompleted],DM.DivisionID as [DivisionID],
				1 as [ROE],DM.Currency
			FROM AccOpeningBalance DM
			LEFT JOIN (SELECT Entityid, IsSupplier FROM Entity) E
			ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (	SELECT Entityid, useec, - isnull(amtcurrent,0) as [TotalIncl], dateadd(d,0,datecreated) as [DateCompleted] FROM AccOpeningBalance
					UNION ALL
					SELECT Entityid, useec, - isnull(amt30,0) as [TotalIncl], dateadd(d,-30,datecreated) as [DateCompleted] FROM AccOpeningBalance
					UNION ALL
					SELECT Entityid, useec, - isnull(amt60,0) as [TotalIncl], dateadd(d,-60,datecreated) as [DateCompleted] FROM AccOpeningBalance
					UNION ALL
					SELECT Entityid, useec, - isnull(amt90,0) as [TotalIncl], dateadd(d,-90,datecreated) as [DateCompleted] FROM AccOpeningBalance
					UNION ALL
					SELECT Entityid, useec, - isnull(amt120,0) as [TotalIncl], dateadd(d,-120,datecreated) as [DateCompleted] FROM AccOpeningBalance
				) OB
			ON DM.Entityid = OB.Entityid AND isnull(dm.Useec,0) = isnull(OB.UseEc,0)
			WHERE isnull(e.IsSupplier, 0) = @IsSupplier
    ) A 
   LEFT JOIN (SELECT EntityID as [EntID] , DateCreated FROM AccOpeningBalance ) OB
   ON A.EntityID = OB.EntID
   WHERE (OB.DateCreated is null OR A.DateCompleted >= OB.DateCreated ) OR A.DocType = 'Opening Balance'
)B
LEFT JOIN (SELECT EntityID, AlternateCompanyID, SalesSolutionID FROM Entity) EE 
	ON B.EntityID = EE.EntityID
LEFT JOIN (SELECT EntityID, Switchboard, Email,InvoiceTo,accstatid, AccountNum as [Account], Company, CreditLimit,EntityCategoryID,SalesConsID,SalesSolutionID FROM Entity) E 
	ON	(@GroupByHoldingCo = 0 AND EE.EntityID = E.EntityID )
		OR
		(@GroupByHoldingCo = 1 AND CASE WHEN isnull(EE.AlternateCompanyID,0) = 0 THEN EE.EntityID ELSE EE.AlternateCompanyID END  = E.EntityID)
LEFT JOIN (SELECT Max(EntityAddressID) as [EntityAddressID], EntityID FROM EntityAddress WHERE AddressType like '%Post%' GROUP BY EntityID ) EAM 
	ON E.EntityID = EAM.EntityID
LEFT JOIN (SELECT EntityAddressID, isnull(Address1,'') + CASE WHEN isnull(Address2,'') <> '' THEN ', ' + isnull(Address2,'') ELSE '' END + CASE WHEN isnull(Address3,'') <> '' THEN ', ' + isnull(Address3,'') ELSE '' END  as [Postal Address],City, Region, Country, Code FROM EntityAddress) EA 
	ON EAM.[EntityAddressID] = EA.[EntityAddressID]
LEFT JOIN (Select isnull(firstname,'') + ' ' + isnull(surname,'') as [AccContact], entitycontactid from entitycontact) AccEC
	on accec.entitycontactid = E.InvoiceTo
LEFT JOIN (select lookupid,value from lookup) ll
	on ll.lookupid = e.accstatid
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [SalesRep] FROM Staff) Ssolrep
	ON E.SalesSolutionID = Ssolrep.StaffID
LEFT JOIN (SELECT * FROM Lookup) LEC
	ON e.EntityCategoryID = LEC.LookupID 


Group By E.Entityid, Account, Company,Currency, E.Switchboard,E.Email,AccEC.AccContact,ll.value,
 EA.[Postal Address], EA.City, EA.Region, EA.Country, EA.Code, Ssolrep.SalesRep, E.CreditLimit, LEC.Value

HAVING Sum(isnull([Current],0)) + sum(isnull([30days],0)) + Sum(isnull([60days],0)) + sum(isnull([90days],0)) + sum(isnull([120days],0)) <> 0.00

ORDER BY Company
GO