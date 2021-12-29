SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_Resource_Components]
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
	Declare @TotalLanded float=0
	set @Count=(select COUNT(rc.ResourceComponentID)
	from ResourceComponent rc
	where rc.ResourceID=@ResourceID)

	set @TotalLanded=(select SUM(isnull(rc.LandedCost,0))
	from ResourceComponent rc
	where rc.ResourceID=@ResourceID)

	select @Count 'RowCount',@TotalLanded Total,rc.*,
	stk.StockCode+' '+stk.StockDescription StockName,
	pc.Value PriceCategoryName
	from ResourceComponent rc
	left join AccStock stk on rc.StockID=stk.StockID
	left join Lookup pc on rc.PriceCategoryID=pc.LookupID
	where rc.ResourceID=@ResourceID
	order by rc.ResourceComponentID
	OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
End
GO