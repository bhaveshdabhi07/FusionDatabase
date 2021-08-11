SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_CLAIMS_LINEITEM]
AS
select accExpenseID, ExpenseClaimID, Convert(varchar, DateIncurred, 101) as [DateIncurred],
Company, AE.EntityID, DivisionID, L.Value as [Division],Comments,Descr as [Description],IJ.ProjectID as [JobID],
ProjectName as [Job], StaffID, StockDescription as [Expense], Qty,
convert(Varchar,cast(priceex as money),1) as [PriceExVAT],  
convert(Varchar,cast(totalex as money),1) as [TotalExVAT],
convert(Varchar,cast(totalvat as money),1) as [TotalVAT],
convert(Varchar,cast(TotalInc as money),1) as [TotalInclVAT]
FROM AccExpenses AE
LEFT JOIN (SELECT EntityID, Company From Entity) E
ON AE.EntityID = E.Entityid
LEFT JOin (SELECT ProjectID, ProjectName FROM Projects) IJ
ON AE.ProjectID = IJ.ProjectID
LEFT JOIN (SELECT StockID, StockDescription FROM AccStock) STK
ON AE.StockID = Stk.StockID
LEFT JOIN (SELECT LookupID, Class, Value FROM Lookup Where Class='Divisions') L
ON AE.DivisionID = L.LookupID
GO