SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetOnBackOrder](@StockID INT)
	RETURNS FLOAT
AS
BEGIN
	DECLARE @Return FLOAT

	SET @Return = (

	SELECT SUM(SOQty - InvQty) as TotalBO FROM 
	(
		SELECT min(DD.LineID) as [LineID], DM.EntityID, DD.StockCode, DD.StockDescription, DD.StockID,
		sum(CASE WHEN DM.DocType = 'Sales Order' THEN DD.Qty Else 0 END) as [SOQty],
		sum(CASE WHEN DM.DocType = 'Invoice' THEN DD.Qty Else 0 END) as [InvQty],
		sum(CASE WHEN DM.DocType = 'Sales Order' THEN  PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(Tax,0) /100 + 1) ELSE 0 END) as [SOVal],
		sum(CASE WHEN DM.DocType = 'Invoice' THEN  PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(Tax,0) /100 + 1) ELSE 0 END) as [InvVal],
		min(DateCreated) as [DateCreated], max(DateCompleted) as [LastDate],
		isnull(DD.ProjectID, DM.ProjectID) as [ProjectID],DM.DivisionID,
		ClientPO
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus,DateCreated, DateCompleted, ProjectID,Entityid,ClientPO,DivisionID FROM DEBTOR_MASTER) DM
		ON DD.DocID = DM.DocID
		where doctype in ('Sales Order', 'Invoice')

		Group by DM.EntityID, DD.StockCode, DD.StockDescription,isnull(DD.ProjectID, DM.ProjectID),ClientPO,DD.StockID,DM.DivisionID
		) A
	WHERE (SoQty <> 0 AND (InvQty - SOQty < 0))
	AND StockID = @StockID)

	RETURN @Return 
	
END
GO