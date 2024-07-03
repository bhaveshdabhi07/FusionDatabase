SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_DOCUMENT_FLOW_LIST](
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max)
 )
 AS
 BEGIN
--Created by : Bhavesh Dabhi
--Created date : 2024/07/03
--Modified by : 
--Last modified : 
--Comments    : 
if @Length = -1 Set @Length = 2147483647  

	Select
	   DF.DocumentFlowID,
	   L.Value as [Division],
	   TriggerDocument as [TriggerDocument],
	   NewDocument as [NewDocument],
	   TriggerStatus as [TriggerStatus],
	   'Whenever a ' + ISNULL(DF.TriggerDocument,'') + ' is set to ' + ISNULL(DF.TriggerStatus,'') + ', ' + CASE WHEN ISNULL(DF.AddToExisting,0) = 1 THEN ' add to existing ' ELSE ' create New ' END + ISNULL(DF.NewDocument,'') + ' for each ' + ISNULL(ForEach,'') + ', based on the ' + ISNULL(NamedFrom,'') + ' field.' as [Template]
	into #DocumentflowList
	From DocumentFlow DF
	Left Join (Select LookupID, Value From Lookup where Class = 'Divisions'
	UNION ALL
	Select 0,'All') L
	ON DF.DivisionID = L.LookupID
	

	Declare @DOCUMENTCOUNT INT
	--Count Query
	select @DOCUMENTCOUNT=COUNT(DocumentFlowID) from #DocumentflowList

	--SP
	select @DOCUMENTCOUNT [RowCount],p.DocumentFlowID,p.Division,p.TriggerDocument,p.NewDocument,p.TriggerStatus,
	p.Template
	from #DocumentflowList p
	order by
	CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
				THEN p.Division END ASC,
		  CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
				THEN p.Division END DESC,
	CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
				THEN p.TriggerDocument END ASC,
		  CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
				THEN p.TriggerDocument END DESC,
	CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
				THEN p.NewDocument END ASC,
		  CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
				THEN p.NewDocument END DESC,
	CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
				THEN p.TriggerStatus END ASC,
		  CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
				THEN p.TriggerStatus END DESC,
	CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
				THEN p.Template END ASC,
		  CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
				THEN p.Template END DESC,
	CASE WHEN @SortBy = 0
				THEN p.DocumentFlowID END DESC
	OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
END
GO