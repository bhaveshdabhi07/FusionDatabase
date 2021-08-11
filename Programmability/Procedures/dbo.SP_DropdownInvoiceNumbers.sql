SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_DropdownInvoiceNumbers]
	-- Add the parameters for the stored procedure here
   @EntityID int = null,
   @DivisionID int = null,
   @Type int = null
AS
BEGIN

IF(@Type = 1)
BEGIN
	Select ID,Name from (SELECT
	DM.DocID as ID,  CAST(DM.DocNo AS VARCHAR) + ' | ' + CONVERT(VARCHAR, DM.DateCompleted, 111) + ' | ' + DM.Currency + CONVERT(VARCHAR,CAST(DD1.InvoiceTotalIncl AS MONEY),1) AS Name
	FROM DEBTOR_MASTER DM
	LEFT JOIN (SELECT 
	                        DD.DocID, 
	                        SUM((DD.Qty * DD.PriceEx) / isnull(DM1.ROE,1) * ((100- isnull(DD.DiscPerc,0)) /100) *  (1 + isnull(DD.HandlingFeePerc,0) /100)  * (1 + DD.Tax/100)) AS [InvoiceTotalIncl]
	                  FROM DEBTOR_DETAIL DD
	                  LEFT JOIN DEBTOR_MASTER DM1
	                        ON DM1.DocID = DD.DocID
	                  WHERE DM1.DocType LIKE 'Invoice'
	                  GROUP BY DD.DocID) DD1
	      ON DD1.DocID = DM.DocID
	WHERE DM.DocType LIKE 'Invoice' AND DM.POS = 1
	AND DM.DocID NOT IN (select InvoiceDocID from DEBTOR_PAYMENT where EntityID = @EntityID OR  @EntityID in ('0','') or @EntityID is null)
	AND ( DM.DivisionID = @DivisionID or @DivisionID in ('0','') or @DivisionID is null)
	AND (DM.EntityID = @EntityID or  @EntityID in ('0','') or @EntityID is null)) A where A.Name is not null
END
ELSE
BEGIN
	Select ID,Name from (SELECT
	DM.DocID as ID,  CAST(DM.DocNo AS VARCHAR) + ' | ' + CONVERT(VARCHAR, DM.DateCompleted, 111) + ' | ' + DM.Currency + CONVERT(VARCHAR,CAST(DD1.InvoiceTotalIncl AS MONEY),1) AS Name
	FROM DEBTOR_MASTER DM
	LEFT JOIN (SELECT 
	                        DD.DocID, 
	                        SUM((DD.Qty * DD.PriceEx) / isnull(DM1.ROE,1) * ((100- isnull(DD.DiscPerc,0)) /100) *  (1 + isnull(DD.HandlingFeePerc,0) /100)  * (1 + DD.Tax/100)) AS [InvoiceTotalIncl]
	                  FROM DEBTOR_DETAIL DD
	                  LEFT JOIN DEBTOR_MASTER DM1
	                        ON DM1.DocID = DD.DocID
	                  WHERE DM1.DocType LIKE 'Invoice'
	                  GROUP BY DD.DocID) DD1
	      ON DD1.DocID = DM.DocID
	LEFT JOIN (SELECT 
	                        DM1.PreviousDocID, 
	                        SUM((DD.Qty * DD.PriceEx) / isnull(DM1.ROE,1) * ((100- isnull(DD.DiscPerc,0)) /100) *  (1 + isnull(DD.HandlingFeePerc,0) /100)  * (1 + DD.Tax/100)) AS [CreditNoteTotalIncl]
	                  FROM DEBTOR_DETAIL DD
	                  LEFT JOIN DEBTOR_MASTER DM1
	                        ON DM1.DocID = DD.DocID
	                  WHERE DM1.DocType LIKE 'Credit Note'
	                  GROUP BY DM1.PreviousDocID) DDCN
	      ON DDCN.PreviousDocID = DM.DocID
	WHERE DM.DocType LIKE 'Invoice' AND DM.POS = 1
	AND (DDCN.PreviousDocID is null OR ISNULL(DD1.InvoiceTotalIncl,0.00) - ISNULL(DDCN.CreditNoteTotalIncl,0.00) > 0)
	
	AND ( DM.DivisionID = @DivisionID or @DivisionID in ('0','') or @DivisionID is null)
	AND (DM.EntityID = @EntityID or  @EntityID in ('0','') or @EntityID is null)) A where A.Name is not null
	
	END
END
GO