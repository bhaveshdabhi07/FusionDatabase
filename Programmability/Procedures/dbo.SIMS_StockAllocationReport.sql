SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SIMS_StockAllocationReport]
	@Start BIGINT = null,
	@Length BIGINT = null,
	@SortColumn AS INT = null,
	@SortDir AS NVARCHAR(10) = null,
	@Dealer AS varchar(max) = null,
	@SubDealer AS varchar(max) = null,
	@BoxNo AS varchar(max) = null,
	@BrickNo AS varchar(max) = null,
	@SimSerialNo AS varchar(max)  = null,
	@Ids [IntArray] READONLY,
	@ShowUnallocated bit = null
AS
BEGIN
-- =============================================
-- Author:		Shimyon Parmar
-- Create date: 2019-03-22
-- =============================================
SET NOCOUNT ON;

--DECLARE @Start BIGINT = 0;
--DECLARE @Length BIGINT = 10;
--DECLARE @Year Int = null;
--DECLARE @Month Int = 1;
--DECLARE @ProductType AS varchar(max) = null;

DECLARE @idscount int = (select count(*) from @Ids)

SELECT ot.*
FROM
(
	SELECT cast(COUNT(*) OVER () as int) AS ROW_COUNT,
	cast(ROW_NUMBER() OVER (ORDER BY s.SIMSStockID) as int) As [Key],
	cast(s.SIMSStockID as int) as SIMSStockID,
	s.EntityID,
	s.SimKitBoxNo,
	s.SimKitBrickNo,
	s.SimNo,
	s.StockAllocated,
	s.NetworkProvider,
	e.Company as Dealer,
	ee.Company as SubDealer
	FROM SIMS_STOCK s
	left join Entity e on s.EntityID = e.EntityID
	left join Entity ee on s.SubDealerID = ee.EntityID

	WHERE 
	(@Dealer IS NULL OR e.Company like '%' + @Dealer + '%' ) AND
	(@SubDealer IS NULL OR ee.Company like '%' + @SubDealer + '%' ) AND
	(@BoxNo IS NULL OR s.SimKitBoxNo like '%' + @BoxNo + '%' ) AND
	(@BrickNo IS NULL OR s.SimKitBrickNo like '%' + @BrickNo + '%' ) AND
	(@SimSerialNo IS NULL OR s.SimNo like '%' + @SimSerialNo + '%' ) AND 
	((@ShowUnallocated = 1 AND s.EntityID is null)
	OR (ISNULL(@ShowUnallocated,0) = 0 AND s.EntityID is not null))
) ot
WHERE ot.[Key] > @Start AND (ot.[Key] <= (@length + @Start) OR @Length = -1);
	

END
GO