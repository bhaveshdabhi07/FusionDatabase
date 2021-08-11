SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SPTransaction_Statements] --exec [SPTransaction_Statements] 117935,14265,'R','20160518','20160718'
(
@Entityid as integer,
@DivID as integer,
@Currency as varchar(50),
@date as Datetime,
@StartDate  as Datetime
)
AS
DECLARE @IsSupplier as bit
Set @Date = '20160728'
Set @StartDate =  '20160301'
Set @IsSupplier = 0

--cv_acc_debtorsControl_man

Select * from 

(

SELECT B.Entityid + '#' + ISNULL(Currency, 'R') as EID,Account,Company as [Client],[AccContact] as [Contact],E.Switchboard as [Phone], E.Email,ll.value as [Account Status], Currency, 
     convert(varchar,cast(Sum(isnull([Current],0)) as money),1) as [Current], 
     convert(varchar,cast(sum(isnull([30days],0)) as money),1) as [30 Days], 
     convert(varchar,cast(Sum(isnull([60days],0)) as money),1) as [60 Days], 
     convert(varchar,cast(sum(isnull([90days],0)) as money),1) as [90 Days], 
     convert(varchar,cast(sum(isnull([120days],0)) as money),1) as [120+ Days], 
     convert(varchar,cast(Sum(isnull([Current],0)) + sum(isnull([30days],0)) + Sum(isnull([60days],0)) + sum(isnull([90days],0)) + sum(isnull([120days],0)) as money),1) as [Outstanding Balance]
, dbo.[fnRemoveNonNumericCharacters](B.Entityid) as Entityid
FROM (
		SELECT Entityid, DivisionID, Currency,EntityCategoryID,SalesConsID, 
		CAST(cast(Case When DateCompleted >= dateadd(d,-30,@Date)  then Totalincl End as DECIMAL(20,8)) as decimal(20,2)) as [Current],
		CAST(cast(Case When DateCompleted Between dateadd(d,-60,@Date) And dateadd(d,-30,@Date) then Totalincl End as DECIMAL(20,8)) as decimal(20,2)) as [30Days], 
		CAST(cast(Case When DateCompleted Between dateadd(d,-90,@Date) And dateadd(d,-60,@Date) then Totalincl End as DECIMAL(20,8)) as decimal(20,2))  as [60Days], 
		CAST(cast(Case When DateCompleted Between dateadd(d,-120,@Date) And dateadd(d,-90,@Date) then Totalincl End as DECIMAL(20,8)) as decimal(20,2)) as [90Days],
		CAST(cast(Case When DateCompleted < dateadd(d,-120,@Date) then Totalincl  End as DECIMAL(20,8)) as decimal(20,2)) as [120Days] 	
		FROM (
			--Invoices
			SELECT DM.DocID, DM.DocType, Case when isnull(DM.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(EH.EntityID,DM.Entityid)) As [EntityID] , 
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], TotalIncl / isnull(DM.ROE,1) as [TotalIncl], 
			DateCompleted,DivisionID,ROE,Currency,
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID], isnull(EH.SalesConsID,E.SalesConsID) as [SalesConsID]
			FROM DEBTOR_MASTER DM
			LEFT JOIN (SELECT DocID, cast(Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as decimal(20,8)) as [TotalIncl] FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 Group by docid) DD
			ON DM.DocID = DD.DocID
			LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID, AlternateCompanyID FROM Entity) E
			ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (SELECT Entityid, Accountnum, Company	,EntityCategoryID,SalesConsID FROM Entity) EH
			ON E.AlternateCompanyID = EH.EntityID AND isnull(DM.UseEC,0) = 0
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
			'EN' + Convert(varchar,isnull(EH.EntityID,LAD.EntityID)),
			isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) as [Account], isnull(EH.Company,E.Company),
			(isnull(Debit,0) - isnull(Credit,0)) / isnull(LAM.ROE,1),isnull(DM.DateCompleted,LAD.AdjustDate), LAD.DivisionID,isnull(LAM.ROE,1) as [ROE], 
			isnull(LAM.Currency,'') as [Currency],
			isnull(EH.EntityCategoryID,E.EntityCategoryID),isnull(EH.SalesConsID,E.SalesConsID)
			FROM LEDGER_ADJUST_MASTER LAM
			LEFT JOIN (SELECT * FROM LEDGER_ADJUST_DETAIL) LAD 
			ON LAM.DocID= LAD.DocID
			LEFT JOIN (SELECT EntityID,AccountNum, Company, IsSupplier, EntityCategoryID, SalesConsID,AlternateCompanyID FROM Entity) E
			ON LAD.EntityID = E.EntityID
			LEFT JOIN (SELECT EntityID,AccountNum, Company, IsSupplier, EntityCategoryID, SalesConsID FROM Entity) EH
			ON E.AlternateCompanyID = EH.EntityID
			LEFT JOIN (SELECT DocID, DateCompleted FROM DEBTOR_MASTER) DM
			ON LAD.InvoiceDocID = DM.DocID
			WHERE isnull(LAD.EntityID,0) <> 0
			AND isnull(E.IsSupplier,0)  = 0
			AND isnull(LAM.IsComplete,0) = 1
			AND LAD.AdjustDate <@Date 

			Union all
        
			--Allocated Credit Notes
			SELECT DM.DocID, DM.DocType, Case when isnull(DM.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(E.AlternateCompanyID,DM.Entityid)) As [EntityID] , 
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
			(-1) *  (TotalIncl / isnull(DM.ROE,1)) as [TotalIncl], 
			Case WHEN PrevCompleted is null then DM.DateCompleted Else PrevCompleted END as [DateCompleted],DivisionID,
			DM.ROE,DM.Currency, 
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID],isnull(EH.SalesConsID,E.SalesConsID)
			FROM DEBTOR_MASTER DM
			LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl] FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 group by docid) DD
			ON DM.DocID = DD.DocID
			LEFT JOIN (SELECT DocID, DateCompleted as [PrevCompleted] FROM DEBTOR_MASTER ) DM2
			ON DM.PreviousDocid = Dm2.DocID
			LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
			ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID FROM Entity) EH
			ON E.AlternateCompanyID = EH.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
			ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
			LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
			ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
			WHERE DocType in ('Credit Note', 'Supplier Credit Note') And DocStatus = 'Completed' and isnull(DM.Previousdocid,0) <> 0
			And DM.DateCompleted <@date 
			AND DM.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01')

			UNION ALL 

			--Un-Allocated Credit Notes
			SELECT DM.DocID, DM.DocType, Case when isnull(DM.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(E.AlternateCompanyID,DM.Entityid)) As [EntityID] , 
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
			(-1) * (TotalIncl / isnull(DM.ROE,1)) as [TotalIncl],
			Case WHEN PrevCompleted is null then DM.DateCompleted Else PrevCompleted END as [DateCompleted],DivisionID,
			DM.ROE,DM.Currency,
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID], isnull(EH.SalesConsID,E.SalesConsID)
			FROM DEBTOR_MASTER DM
			LEFT JOIN (SELECT DocID,Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl] FROM DEBTOR_DETAIL where isnull(ComponentOfLineID,0) = 0 group by docid) DD
			ON DM.DocID = DD.DocID
			LEFT JOIN (SELECT DocID, DateCompleted as [PrevCompleted] FROM DEBTOR_MASTER ) DM2
			ON DM.PreviousDocid = Dm2.DocID
			LEFT JOIN (SELECT Entityid, Accountnum,Company,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
			ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (SELECT Entityid, Accountnum,Company,EntityCategoryID,SalesConsID FROM Entity) EH
			ON E.AlternateCompanyID = EH.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
			ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
			LEFT JOIN (SELECT PaymentDocID, sum(PaymentPortion) as [Allocated] FROM DEBTOR_PAYMENT group by PaymentDocID) DP
			ON DM.DocID = DP.PaymentDocID 
			LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
			ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
			WHERE DocType in ('Credit Note','Supplier Credit Note') And DocStatus = 'Completed' and isnull(DM.Previousdocid,0) = 0
			and DM.DateCompleted < @Date  
			AND DM.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01')        

			Union all

			--Payments
			SELECT DM.PaymentDocID, 'Payment Receipt', Case when isnull(DM3.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(E.AlternateCompanyID,DM.Entityid)) As [EntityID] , 
			Case when isnull(DM3.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
			Case when isnull(DM3.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
			(-1) * (isnull(PaymentPortion,0) + isnull(SettlementDiscount,0) /*/ isnull(DM3.ROE,1)*/ ) as [TotalIncl], 
			Case WHEN PrevCompleted is null then DM3.DateCompleted Else PrevCompleted END as [DateCompleted], DM3.DivisionID,
			DM3.ROE,DM3.Currency,
			Case when isnull(DM3.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID],
			isnull(EH.SalesConsID,E.SalesConsID)
			FROM DEBTOR_PAYMENT DM
			LEFT JOIN (SELECT DocID, DateCompleted as [PrevCompleted],DivisionID FROM DEBTOR_MASTER ) DM2
			ON DM.InvoiceDocID = Dm2.DocID
			LEFT JOIN (SELECT DocID, DateCompleted,DocType,EntityID,UseEC,DivisionID,ROE,Currency,Period FROM DEBTOR_MASTER) DM3
			ON DM.PaymentDocID = DM3.DocID
			LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
			ON DM3.EntityID = E.EntityID AND isnull(DM3.UseEC,0) = 0
			LEFT JOIN (SELECT Entityid, Accountnum,Company,EntityCategoryID,SalesConsID FROM Entity) EH
			ON E.AlternateCompanyID = EH.EntityID AND isnull(DM3.UseEC,0) = 0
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
			'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID)  as [Account],E.Company,
			-CASE when isnull(-1 * Amt120,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt120,0) 
			ELSE	
				CASE WHEN isnull(-1 * Amt120,0) > isnull(Paid,0) AND isnull(Paid,0) > 0 THEN isnull(Paid,0) END
			END as [TotalIncl],
			dateadd(d,-120,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date   AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-120,datecreated) < @Date

			UNION ALL

			-- 90 Day OB Payments
			SELECT  OB.EntityID, 'Opening Balance',
			'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
			-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt90,0) 
			ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0)  > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0) END
			END as [TotalIncl],
			dateadd(d,-90,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date  AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-90,datecreated) < @Date

			UNION ALL

			-- 60 Day OB Payments
			SELECT  OB.EntityID, 'Opening Balance',
			'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
			-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt60,0) 
			ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) END
			END as [TotalIncl],
			dateadd(d,-60,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date  AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-60,datecreated) < @Date

			UNION ALL

			-- 30 Day OB Payments
			SELECT  OB.EntityID, 'Opening Balance',
			'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
			-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt30,0) 
			ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) - isnull(-1 * Amt60,0) END
			END as [TotalIncl],
			dateadd(d,-30,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date  AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-30,datecreated) < @Date

			UNION ALL

			-- Current OB Payments
			SELECT  OB.EntityID,'Opening Balance',
			'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
			-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) + isnull(-1 * AmtCurrent,0) <= isnull(Paid,0) THEN  isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) - isnull(-1 * Amt60,0) - isnull(-1 * Amt30,0)
			ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) + isnull(-1 * AmtCurrent,0) > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0)  + isnull(-1 * Amt30,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) - isnull(-1 * Amt60,0) - isnull(-1 * Amt30,0) END
			END as [TotalIncl],
			dateadd(d,-0,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-0,datecreated) < @Date
			
			UNION ALL

			-- Negative OB Payments
			SELECT  PaymentDocID, 'Opening Balance',
			'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
			- isnull(Paid,0) as [TotalIncl],
			dateadd(d,-0,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
			FROM AccOPENINGBALANCE OB
			LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid], DPi.PaymentDocID FROM DEBTOR_PAYMENT DPi
					LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
					ON DPi.PaymentDocID = DMi.DocID
					where InvoiceDocID = -1 AND DMi.DateCompleted < @Date AND DMi.DocType = 'Payment Receipt'  Group by Entityid, DPi.PaymentDocID) DP
			ON OB.Entityid = DP.EntityID
			LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
			ON OB.Entityid  = E.EntityID
			WHERE isnull(Paid,0) < 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-0,datecreated) < @Date
	
			UNION ALL
			
			--OB Settlement discounts
			SELECT DM.PaymentDocID, 'OB Settlement Discount', Case when isnull(DM3.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(E.AlternateCompanyID,DM.Entityid)) As [EntityID] , 
			Case when isnull(DM3.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
			Case when isnull(DM3.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
			(-1) * isnull(SettlementDiscount,0)  as [TotalIncl], 
			DM3.DateCompleted, DM3.DivisionID,
			DM3.ROE,DM3.Currency,
			Case when isnull(DM3.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID],
			isnull(EH.SalesConsID,E.SalesConsID)
			FROM DEBTOR_PAYMENT DM
			LEFT JOIN (SELECT DocID, DateCompleted,DocType,EntityID,UseEC,DivisionID,ROE,Currency,Period FROM DEBTOR_MASTER) DM3
			ON DM.PaymentDocID = DM3.DocID
			LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
			ON DM3.EntityID = E.EntityID AND isnull(DM3.UseEC,0) = 0
			LEFT JOIN (SELECT Entityid, Accountnum,Company,EntityCategoryID,SalesConsID FROM Entity) EH
			ON E.AlternateCompanyID = EH.EntityID AND isnull(DM3.UseEC,0) = 0
			LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
			ON DM3.EntityID = EC.EntityContactID AND isnull(DM3.UseEC,0) = 1
			LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
			ON DM3.Entityid = AOB.EntityID AND isnull(DM3.UseEC,0) = isnull(AOB.UseEC,0) AND DM3.DivisionID = AOB.DivID
			where InvoiceDocID = -1 and dm3.doctype in ('Payment Receipt', 'Supplier Payment')
			and dm3.datecompleted < @date  
			AND DM3.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01') 
	
			UNION ALL
			
			--Opening balances 
			SELECT  OB.EntityID, 'Opening Balance',
			CASE isnull(DM.UseEC,0) when 0 then 'EN' when 1 then 'EC' END + Convert(varchar,isnull(E.AlternateCompanyID,DM.EntityID)) as [ID],
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
			OB.TotalIncl,
			OB.[DateCompleted],DM.DivisionID as [DivisionID],
				1 as [ROE],DM.Currency,
			Case when isnull(DM.UseEC,0) = 0 THEN isnull(E.EntityCategoryID,EH.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID],
			isnull(EH.SalesConsID, E.SalesConsID)
			FROM AccOpeningBalance DM
			LEFT JOIN (SELECT Entityid, Accountnum, Company,IsSupplier,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
			ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (SELECT Entityid, Accountnum,Company,IsSupplier,EntityCategoryID,SalesConsID FROM Entity) EH
			ON E.AlternateCompanyID = EH.EntityID AND isnull(DM.UseEC,0) = 0
			LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
			ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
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
   LEFT JOIN (SELECT 'EN' + convert(varchar,EntityID) as [EntID] , DateCreated FROM AccOpeningBalance ) OB
   ON A.EntityID = OB.EntID
   WHERE (OB.DateCreated is null OR A.DateCompleted >= OB.DateCreated ) OR A.DocType = 'Opening Balance'
)B
LEFT JOIN (SELECT EntityID, Switchboard, Email,InvoiceTo,accstatid, AccountNum as [Account], Company FROM Entity) E ON B.EntityID = 'EN' + convert(varchar,E.EntityID)
LEFT JOIN (Select isnull(firstname,'') + ' ' + isnull(surname,'') as [AccContact], entitycontactid from entitycontact) AccEC
	on accec.entitycontactid = e.InvoiceTo
LEFT JOIN (select lookupid,value from lookup) ll
	on ll.lookupid = e.accstatid
Group By B.Entityid, Account, Company,Currency, E.Switchboard,E.Email,AccEC.AccContact,ll.value

) TH
--,[SPTransaction] (117935,14265,'R','20160718','20160301') L.[EntityID TO]=TH.EntityID
GO