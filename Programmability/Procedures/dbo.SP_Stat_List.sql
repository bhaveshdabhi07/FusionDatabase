SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_Stat_List]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max)
)
as
Begin
	Declare @RowCount int
	select @RowCount=count(AccStatCodeID) from AccStatCode

	select  @RowCount as 'RowCount',ac.AccStatCodeID,ac.Code,ac.Description,ac.StatGroupID,
	gp.Value StatGroupName
	from AccStatCode ac
	left join Lookup gp on ac.StatGroupID=gp.LookupID
	order by
CASE WHEN @SortBy = 0 AND @SortOrder = 'ASC'
            THEN ac.Code END ASC,
      CASE WHEN @SortBy = 0 AND @SortOrder = 'DESC'
            THEN ac.Code END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN ac.Description END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN ac.Description END DESC,
	CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN gp.Value END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN gp.Value END DESC,
	CASE WHEN @SortBy = 0 
            THEN ac.Code END ASC
		OFFSET    @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
End
GO