SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SPTransaction] --exec [SPTransaction] 55080,1,'R','2016-06-29','2016-07-29'
(
@Entityid as integer,
@Divisionid as integer,
@Currency as varchar(50),
@StartDate  as Datetime,
@EndDate as Datetime

)

as
SET NOCOUNT ON
SET ANSI_WARNINGS OFF

Declare @Date as datetime
Declare @UseEC as bit

DECLARE @IsSupplier as bit
Set @IsSupplier = 0
Set  @Date = @EndDate
Set @UseEc = 0
IF OBJECT_ID(N'tempdb..#StatTran', N'U') IS NOT NULL 
BEGIN
    DROP TABLE #StatTran;
END




CREATE TABLE #StatTran
(
[ID] int Identity(1,1),
[Doc. No.] varchar(50),
[Document] varchar(50),
[Doc. Date] datetime,
[Currency] Varchar(20),
[Total Incl. VAT]  Decimal(20,8),
[Outstanding] Decimal(20,8),
[Comments] varchar(4000),
[Allocated To] varchar(100),
[EntityID TO] bigint
)


INSERT INTO #StatTran([Doc. No.],[Document],[Doc. Date],[Currency],[Total Incl. VAT], [Comments], [Allocated To],[EntityID TO])
SELECT [Doc. No.],[Document],max([Doc. Date]) as [Doc. Date],[Currency],sum(round(round([Total Incl. VAT],2),2)),  max(isnull(A.Memo,'')), [Allocated To]  ,EntityID
FROM (
    --Debtor Docs
    SELECT 
    Case when DM.DateCompleted < @StartDate then '' ELSE  ltrim(isnull(DS.Prefix,'') + ' ' + convert(varchar,DM.DocNo)) END as [Doc. No.] ,
    Case when DM.DateCompleted < @StartDate then 'Opening Balance' ELSE Dm.DocType END as [Document],
    Case when DM.DateCompleted < @StartDate then @StartDate ELSE DM.DateCompleted END as [Doc. Date] ,
    DM.Currency,
    CASE When DM.Doctype in ('Credit Note', 'Supplier Credit Note', 'Payment Receipt', 'Supplier Payment') Then -1 Else 1 End * (DD.TotalIncl / isnull(DM.ROE,1)) as [Total Incl. VAT],
    Case when DM.DateCompleted < @StartDate then '' ELSE DM.Memo  END as [Memo],
    Case when DM.DateCompleted < @StartDate then '' ELSE
		CASE When DM.Doctype in ('Credit Note', 'Supplier Credit Note', 'Payment Receipt', 'Supplier Payment') Then DMPrev.DocType + ' ' + ltrim(isnull(DS.Prefix,'')) + convert(varchar,DMPrev.DocNo) Else '' End 
	END as [Allocated To]
	,DM.EntityID as EntityID
    FROM DEBTOR_MASTER DM
    LEFT JOIN (SELECT EntityID, AlternateCompanyID FROM Entity) E
    ON DM.entityID = E.EntityID
    LEFT JOIN (SELECT DivisionID, Prefix FROM AccDocumentSetup) DS
    ON DM.DivisionID = DS.DivisionID
    LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
    ON DM.Projectid = P.ProjectID
    LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) )  as [TotalIncl] FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 Group by DocID) DD
    ON DM.DocID = DD.DocID
    LEFT JOIN (SELECT DocID, DocNo, DocType FROM DEBTOR_MASTER) DMPrev
    ON DM.PreviousDocID = DMPrev.DocID
    WHERE 
    DM.DocType in ('Invoice', 'Credit Note', 'Supplier Invoice', 'Supplier Credit Note', 'Payment Receipt', 'Supplier Payment')
    AND DM.DocStatus = 'Completed'
    AND (Dm.Entityid = @Entityid OR E.AlternateCompanyID = @EntityID)
    AND isnull(Dm.useEc,0) = @useEC
    AND isnull(DM.Currency,'') = @Currency
    AND (DM.DivisionID = @DivisionID OR @Divisionid = 0)
    AND DM.DateCompleted <= @EndDate

	UNION ALL
	
	--Settlement Discounts
    SELECT 
    Case when DM.DateCompleted < @StartDate then '' ELSE  ltrim(isnull(DS.Prefix,'') + ' ' + convert(varchar,DM.DocNo)) END as [Doc. No.] ,
    Case when DM.DateCompleted < @StartDate then 'Opening Balance' ELSE 'Settlement Discount' END as [Document],
    Case when DM.DateCompleted < @StartDate then @StartDate ELSE DM.DateCompleted END as [Doc. Date] ,
    DM.Currency,
    CASE When DM.Doctype in ('Payment Receipt', 'Supplier Payment') Then -1 Else 1 End * (DP.Discount/ isnull(DM.ROE,1)) as [Total Incl. VAT],
    DM.Memo,
    Case when DM.DateCompleted < @StartDate then '' ELSE
		DMPrev.DocType + ' ' + ltrim(isnull(DS.Prefix,'')) + convert(varchar,DMPrev.DocNo)
	END as [Allocated To]
	,DM.EntityID as EntityID
    FROM DEBTOR_MASTER DM
    LEFT JOIN (SELECT EntityID, AlternateCompanyID FROM Entity) E
    ON DM.entityID = E.EntityID
    LEFT JOIN (SELECT DivisionID, Prefix FROM AccDocumentSetup) DS
    ON DM.DivisionID = DS.DivisionID
    LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
    ON DM.Projectid = P.ProjectID
    LEFT JOIN (SELECT sum(isnull(SettlementDiscount,0)) as [Discount], PaymentDocID, InvoiceDocID  FROM DEBTOR_PAYMENT Group By PaymentDocID,InvoiceDocID HAVING sum(isnull(SettlementDiscount,0)) <> 0 ) DP
    ON DM.DocID = DP.PaymentDocID
    LEFT JOIN (SELECT DocID, DocNo, DocType FROM DEBTOR_MASTER) DMPrev
    ON DP.InvoiceDocID = DMPrev.DocID
    WHERE 
    DM.DocType in ('Payment Receipt', 'Supplier Payment')
    AND DM.DocStatus = 'Completed'
    AND (Dm.Entityid = @Entityid OR E.AlternateCompanyID = @EntityID)
    AND isnull(Dm.useEc,0) = @useEC
    AND isnull(DM.Currency,'') = @Currency
    AND (DM.DivisionID = @DivisionID OR @Divisionid = 0)
    AND DM.DateCompleted <= @EndDate
    AND isnull(DP.Discount,0) <> 0

    UNION ALL

    --Inter-Account Transfers
    SELECT 
    Case when LAD.AdjustDate < @StartDate then '' ELSE   convert(varchar,LAM.DocID) END as [Doc. No.] ,
    Case when LAD.AdjustDate < @StartDate then 'Opening Balance' ELSE 'Inter-Account Transfer' END as [Document],
    Case when LAD.AdjustDate < @StartDate then @StartDate ELSE LAD.AdjustDate END as [Doc. Date] ,      
    isnull(LAM.Currency,'') as [Currency],
    (isnull(Debit,0) - isnull(Credit,0)) / isnull(LAM.ROE,1) as [Total Incl],
    LAM.TransNotes,
    Case when LAD.AdjustDate < @StartDate  then '' ELSE
		DMPrev.DocType + ' ' +  convert(varchar,DMPrev.DocNo)
	END as [Allocated To]
	,E.EntityID as EntityID
	FROM LEDGER_ADJUST_MASTER LAM
    LEFT JOIN (SELECT * FROM LEDGER_ADJUST_DETAIL) LAD 
    ON LAM.DocID= LAD.DocID
    LEFT JOIN (SELECT EntityID, Company, IsSupplier, EntityCategoryID, SalesConsID, AlternateCompanyID FROM Entity) E
    ON LAD.EntityID = E.EntityID
    LEFT JOIN (SELECT DocID, DocNo, DocType FROM DEBTOR_MASTER) DMPrev
    ON LAD.InvoiceDocID = DMPrev.DocID
    WHERE 
    isnull(LAM.IsComplete,0) = 1
    AND (LAD.Entityid = @Entityid OR E.AlternateCompanyID = @EntityID)
    AND isnull(LAM.Currency,'')  = @Currency
    AND (LAD.DivisionID = @DivisionID OR @Divisionid = 0)
    AND LAD.AdjustDate <= @EndDate

    
    UNION ALL
    
    SELECT '', 'Opening Balance', 
    Case when DateCreated < @StartDate then @StartDate ELSE DateCreated END as [Doc. Date],
    DM.Currency,
    CASE WHEN isnull(useEc,0) = 0 and isnull(E.Issupplier,0) = 0 then -1 
         WHEN isnull(useEc,0) = 1 and isnull(EC.Issupplier,0) = 0 then -1 
         WHEN isnull(useEc,0) = 0 and isnull(E.Issupplier,0) = 1 then 1 
    END *
    cast(isnull(AmtCurrent,0) + isnull(amt30,0) + isnull(amt60,0) + isnull(amt90,0) + isnull(amt120,0) as money) as [Total Incl] ,
    null as [Memo],
    null as [Allocated To]
    ,DM.EntityID as EntityID
    FROM AccOpeningBalance DM
    LEFT JOIN (SELECT EntityID, IsSupplier, AlternateCompanyID FROM Entity) E
    ON DM.Entityid = E.Entityid AND isnull(DM.useEC,0) = 0 
    LEFT JOIN (SELECT EntityContactID, IsSupplier FROM EntityContact) EC
    ON DM.Entityid = EC.EntityContactid AND isnull(DM.useEC,0) = 1
    WHERE
    (DM.Entityid = @Entityid OR E.AlternateCompanyID= @EntityID)
    AND isnull(Dm.useEc,0) = @useEC
    AND isnull(DM.Currency,'R') = @Currency
    AND (DM.DivisionID = @DivisionID OR @Divisionid = 0)
    AND DM.DateCreated <= @EndDate
    
) A
Group by [Doc. No.], [Document],  [Currency], [Allocated To],EntityID
ORder by  [Doc. Date]



Update #StatTran
SET Outstanding = isnull(ST3.Outstanding,0)
FROM #StatTran ST4
LEFT JOIN (SELECT ST1.ID, sum(Cast(isnull(ST2.[Total Incl. VAT],0.00) as DECIMAL(20,2))) as [Outstanding]
		FROM #StatTran ST1
		LEFT JOIN #StatTran ST2 ON ST2.[ID] <= ST1.[ID] --ON ST2.[Doc. Date] <= ST1.[Doc. Date]
		Group By ST1.ID
		) ST3
ON ST4.ID = ST3.ID


Update #StatTran SET Outstanding = [Total Incl. VAT] where Document = 'Opening Balance'
--Final report:
SELECT 
--[Doc. No.], 
--[Document], 
--[Allocated To],
--convert(varchar,[Doc. Date],103) as [Doc. Date], 
----Comments,
--[Currency]+ ' ' + dbo.fnFormatNumber((isnull([Total Incl. VAT],0)))  as [Total Incl. VAT],
--[Currency]+ ' ' + dbo.fnFormatNumber((isnull([Outstanding],0)))  as [Outstanding],[EntityID TO]
*
FROM #StatTran J
--ORDER BY convert(datetime,[Doc. Date])

--SET ANSI_WARNINGS ON
--SET NOCOUNT OFF
Left Join 

(

--cv_acc_debtorsControl_man

Select * from 

(

SELECT B.Entityid + '#' + ISNULL(Currency, 'R') as EID,Account,Company as [Client],[AccContact] as [Contact],E.Switchboard as [Phone], E.Email,ll.value as [Account Status], Currency as [Curr], 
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
	WHERE E.EntityID = @Entityid AND (divisionID = @Divisionid OR @Divisionid = 0 )
Group By B.Entityid, Account, Company,Currency, E.Switchboard,E.Email,AccEC.AccContact,ll.value

) TH  )T on J.[EntityID TO]=T.EntityID

Left Join
(
select 

*

from
(
SELECT DS.CoRegNo as [<compreg>],
DS.VatRegNo as [<vatno>],
isnull(DS.Telephone     ,'')as [<companytel>],
ISNULL(DA.Address1,'') AS [<coaddr1>],
ISNULL(DA.Address2,'') AS [<coaddr2>],
ISNULL(DA.Address3,'') AS [<coaddr3>],
ISNULL(DA.Code,'') as [<coaddrcode>],
ISNULL(DA.City,'') as [<coaddrregion>],
CASE WHEN ISNULL(E.IsSupplier,0) = 0 THEN 'Debtor Statement' ELSE 'Creditor Statement' END as [<doctype>],
@Date as [<docdate>],
Case WHEN @UseEC= 0 then E.Company ELSE EC.Client END as [<client>],
Case WHEN @UseEC= 0 then E.Legalname ELSE EC.Client END as [<legalname>],
Case WHEN @UseEC= 0 then ECT.ATT ELSE EC.Client END as [<contact>],
Case WHEN @UseEC= 0 THEN EA.Address1 ELSE ECA.Address1 END as [<address1>],
Case WHEN @UseEC= 0 THEN EA.Address2 ELSE ECA.Address2 END as [<address2>],
Case WHEN @UseEC= 0 THEN EA.Code ELSE ECA.Code END as [<address3>],
Case WHEN @UseEC= 0 THEN EA.city ELSE ECA.city END as [<address4>],
Case WHEN @UseEC= 0 THEN E.AccountNo ELSE EC.AccountNo END as [<account>],
Case WHEN @UseEC= 0 THEN E.VatNum ELSE '' END as [<clientvat>],
Case WHEN @UseEC= 0 THEN E.VatNum ELSE '' END as [<cvat>],
CASE WHEN @UseEC= 0 THEN E.Switchboard ELSE EC.Phone1 END as [<phone>],
CASE WHEN @UseEC= 0 THEN ISNULL(E.Email,'')  ELSE ISNULL(EC.Email,'')  END as [<email>],
E.Fax as [<fax>],
ECT.Cell as [<cell>],
ISNULL(E.compregnum,'') AS [<clientreg>],
ltrim(rtrim(Replace(Replace(isnull(replace(EA.Address1,char(13),'') + char(13),'')
+ isnull(replace(EA.Address2,char(13),'') +  char(13),'')
+ isnull(replace(EA.Address3,char(13),'') + char(13),'')
+ isnull(replace(EA.Code,char(13),'') + char(13),'')
+ isnull(replace(EA.city,char(13),'') + char(13),'')
+ isnull(replace(EA.country,char(13),''),''), char(13) + char(13), Char(13)), char(13) + char(13), Char(13)))) as [<address>],
DS.Terms as [<terms>],
DS.Banking as [<banking>],
DS.Footer as [<footer>],
E.RefNo as [<clientorderno>],
'{totalincl}' as [<totalincl>],
'{120days}' as [<120days>],
'{90days}' as [<90days>],
'{60days}' as [<60days>],
'{30days}' as [<30days>],
'{current}' as [<current>],
ld.value as [<division>]
,E.EntityID
,DS.ProductImage as [Logo]
FROM AccDocumentSetup DS
LEFT JOIN (SELECT Company,Legalname, InvoiceTo, Entityid, VatNum,Isnull(Accountnum,Entityid) as [AccountNo], Switchboard, fax, compregnum,Email, IsSupplier, RefNo from Entity ) E
ON E.Entityid = @Entityid AND @UseEC = 0
LEFT JOIN (SELECT EntityContactID, isnull(firstname, '') + ' ' + isnull(surname,'') as [ATT],Cell FROM EntityContact) ECT
ON  @UseEC = 0 AND ECT.EntityContactID = E.InvoiceTo
LEFT JOIN (SELECT EntityContactID, isnull(firstname, '') + ' ' + isnull(surname,'') as [client], Phone1 ,PostalAddrID, isnull(Accountnum, Entitycontactid) as [AccountNo],Email FROM EntityContact) EC
ON @Entityid = EC.Entitycontactid AND @UseEC = 1
LEFT JOIN (SELECT  top 1 * FROM EntityAddress where Addresstype like '%postal%' and Entityid = @Entityid) EA
ON EA.Entityid = @Entityid 
LEFT JOIN (SELECT * FROM EntityAddress) ECA
ON EC.PostalAddrID = ECA.Entityaddressid
LEFT JOIN Lookup ld on ld.LookupID = DS.DivisionID
LEFT JOIN (SELECT Min(EntityDivisionID) as [EntityDivisionID], EntityID FROM EntityDivision Group BY EntityID) ED
ON E.EntityID = ED.EntityID
LEFT JOIN (SELECT * FROM EntityDivision) ED2
ON ED.EntityDivisionID = ED2.EntityDivisionID 
Left Join ( SELECT * FROM DivisionAddress) DA 
ON E.EntityID = DA.DivisionID 
WHERE
(DS.divisionID = @Divisionid )
OR
(@Divisionid = 0 AND DS.DivisionID = ED2.DivisionID)
) P
)PT on PT.EntityID=T.EntityID

 --exec [SPTransaction] 117935,14265,'R','20160718','20160301'
GO