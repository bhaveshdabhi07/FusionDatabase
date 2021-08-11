SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Proc [dbo].[SP_GetClientCreditDetails] (@EntityID as INT)
as


--Created by		: ???
--Created date		: 2017/08/29 16:03
--Last modified by	: Hal Fynn
--Last modified		: 2018/02/12 10:37


SELECT 
isnull(max(Z.CreditLimit),0) as [CreditLimit],
SUM(isnull(Z.[TotalInclVAT],0)) as [Balance],
isnull(max(Z.PaymentTerms),'C.O.D.') as [PaymentTerms]
FROM 
(
    SELECT 
    DM.EntityID, 
    CASE WHEN Doctype in ( 'Credit Note', 'Payment Receipt') then -1 ELSE 1 END * ([Total Incl. VAT]  / isnull(DM.ROE,1))  as [TotalInclVAT],
    null as  [CreditLimit], null as [PaymentTerms]
    FROM DEBTOR_MASTER DM
    LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 )) as [Total Ex. VAT],
                 Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100)  * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT], 
                 Cast(sum(isnull(CostPriceEx,0) * qty) as money) as [Est. Cost], 
                 Sum(PriceEx * Qty * (( isnull(Discperc,0) )/100)) as [Total Discount]
                 FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 Group by Docid) DD
    ON DM.DocID = DD.Docid
    WHERE DM.EntityID = @Entityid
    AND DocStatus in ('Open', 'Completed', 'Accepted')
    AND DocType in ( 'Invoice', 'Credit Note', 'Payment Receipt')
    
        
    UNION ALL

    SELECT   DD.EntityID,
    (isnull(DD.Debit,0) - isnull(DD.Credit,0)) / isnull(DM.ROE,1)  as [Total Incl. VAT],
    null as  [CreditLimit], null as [PaymentTerms]
    FROM LEDGER_ADJUST_MASTER DM
    LEFT JOIN LEDGER_ADJUST_DETAIL DD 
    ON DM.DocID = DD.DocID
    WHERE (isnull(DM.IsInterAccountTransfer,0) = 1 OR isnull(DM.IsInterLedgerTransfer,0) = 1 )
    AND isnull(DD.EntityID,0) = @EntityID 
    
    UNION ALL
    
    SELECT Entityid, 
	-1 * (ISNULL(AmtCurrent,0) + ISNULL(Amt30,0) + ISNULL(Amt60,0) + ISNULL(Amt90,0) + ISNULL(Amt120,0)),
	null as  [CreditLimit], null as [PaymentTerms]
    FROM AccOPENINGBALANCE 
    WHERE EntityID = @EntityID 
    
    UNION ALL
    
    SELECT EntityID,  0  as [TotalInclVAT], CreditLimit, LPT.Value as [PaymentTerms] FROM 
    Entity E
    LEFT JOIN  (SELECT * FROM Lookup ) LPT
		ON E.PaymentTerms = LPT.LookupID 
    where EntityID = @entityid
    
) Z
GO