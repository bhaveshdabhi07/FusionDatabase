SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[fnEntityDiscountsFromLineID](@iLineID int) Returns @tblED Table(EntityDiscount int)
as
BEGIN
INSERT INTO @tblED(EntityDiscount)
Select /*DL.BranchID, DL.DocumentLineID, DL.DocumentID, DL.DocumentClassID, DL.SubDocID, DL.StockID, ED.PriceCategory,*/ ED.EntityDiscountID
From DocumentLine DL
Join Document D ON D.DocumentID = DL.DocumentID AND D.DocumentClassID = DL.DocumentClassID
			AND D.BranchID = DL.BranchID AND D.SubDocID = DL.SubDocID
Join Stock ST ON ST.StockID = DL.StockID AND ST.BranchID = DL.BranchID
Join EntityDiscount ED ON ED.EntityID = D.EntityID
Join DiscountMapping DM ON DM.PriceCatID = ST.PriceCatID AND ED.EntityDiscountID = DM.EntityDiscountID --AND ST.BranchID = DM.Branch
Where LineClassID = 's' /* Stocking */ AND DL.DocumentLineID = @iLineID
RETURN
END
GO