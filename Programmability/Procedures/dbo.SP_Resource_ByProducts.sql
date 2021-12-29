SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create Procedure [dbo].[SP_Resource_ByProducts]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int,
	@SortOrder as Nvarchar(max),
	@ResourceID int
)
as
Begin
	Declare @Count int=0
	Declare @TotalMaterialCost float=0
	set @Count=(select COUNT(rb.ResourceProductByID)
	from ResourceProductBy rb
	where rb.ResourceID=@ResourceID)

	set @TotalMaterialCost=(select SUM(ISNULL(rb.MaterialCost,0))
	from ResourceProductBy rb
	where rb.ResourceID=@ResourceID)

	select @Count 'RowCount',@TotalMaterialCost Total,rb.*,
	stk.StockCode+' '+stk.StockDescription StockName,
	pc.Value PriceCategoryName
	from ResourceProductBy rb
	left join AccStock stk on rb.StockID=stk.StockID
	left join Lookup pc on rb.PriceCategoryID=pc.LookupID
	where rb.ResourceID=@ResourceID
	order by rb.ResourceProductByID
	OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
End

GO