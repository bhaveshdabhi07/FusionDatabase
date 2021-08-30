SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_PROCESS_FLOW_LIST](
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@TriggerArea as Nvarchar(max),
	@TriggerField as Nvarchar(max),
	@TriggerValue as Nvarchar(max),
	@TriggerSendTo as Nvarchar(max)
 )
 AS
 BEGIN
--Created by : MUBIN SAIYED
--Created date : 2020/12/24
--Modified by : 
--Last modified : 
--Comments    : 

	Declare @PROCESSCOUNT INT
	--Count Query
	select @PROCESSCOUNT=COUNT(ProcessFlowID) from ProcessFlow
	where 
	(@TriggerArea IS NULL OR CharIndex(',' + TriggerArea +',' ,  ',' + @TriggerArea + ',') > 0)
	AND (@TriggerField IS NULL OR CharIndex(',' + TriggerField +',' ,  ',' + @TriggerField + ',') > 0)
	AND (@TriggerValue IS NULL OR CharIndex(',' + TriggerValue +',' ,  ',' + @TriggerValue + ',') > 0)
	AND (@TriggerSendTo IS NULL 
	OR (CharIndex(',' + '1' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToCreator,0) = 1)
	OR (CharIndex(',' + '2' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToSupplier,0) = 1)
	OR (CharIndex(',' + '3' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToAssignee,0) = 1)
	OR (CharIndex(',' + '4' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToClient,0) = 1)
	OR (CharIndex(',' + '5' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToManager,0) = 1)
    OR (CharIndex(',' + '6' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToClientManager,0) = 1))


	--SP
	select @PROCESSCOUNT [RowCount],p.ProcessFlowID,p.TriggerArea,p.DivisionID,isnull(dv.Value,'All') Division,p.TriggerField,
	p.TriggerValue,p.SendToCreator,p.SendToSupplier,p.SendToAssignee,p.SendToClient,p.SendToManager,
	p.SendToClientManager,p.SendViaService from ProcessFlow p
	left join Lookup dv on p.DivisionID=dv.LookupID
	where (@TriggerArea IS NULL OR CharIndex(',' + TriggerArea +',' ,  ',' + @TriggerArea + ',') > 0)
	AND (@TriggerField IS NULL OR CharIndex(',' + TriggerField +',' ,  ',' + @TriggerField + ',') > 0)
	AND (@TriggerValue IS NULL OR CharIndex(',' + TriggerValue +',' ,  ',' + @TriggerValue + ',') > 0)
	AND (@TriggerSendTo IS NULL 
	OR (CharIndex(',' + '1' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToCreator,0) = 1)
	OR (CharIndex(',' + '2' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToSupplier,0) = 1)
	OR (CharIndex(',' + '3' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToAssignee,0) = 1)
	OR (CharIndex(',' + '4' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToClient,0) = 1)
	OR (CharIndex(',' + '5' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToManager,0) = 1)
    OR (CharIndex(',' + '6' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToClientManager,0) = 1))
	order by
	CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
				THEN p.TriggerArea END ASC,
		  CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
				THEN p.TriggerArea END DESC,
	CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
				THEN isnull(dv.Value,'All') END ASC,
		  CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
				THEN isnull(dv.Value,'All') END DESC,
	CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
				THEN p.TriggerField END ASC,
		  CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
				THEN p.TriggerField END DESC,
	CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
				THEN p.TriggerValue END ASC,
		  CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
				THEN p.TriggerValue END DESC,
	CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
				THEN p.SendToCreator END ASC,
		  CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
				THEN p.SendToCreator END DESC,
	CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
				THEN p.SendToSupplier END ASC,
		  CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
				THEN p.SendToSupplier END DESC,
	CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
				THEN p.SendToAssignee END ASC,
		  CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
				THEN p.SendToAssignee END DESC,
	CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
				THEN p.SendToClient END ASC,
		  CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
				THEN p.SendToClient END DESC,
	CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
				THEN p.SendToManager END ASC,
		  CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
				THEN p.SendToManager END DESC,
	CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
				THEN p.SendToClientManager END ASC,
		  CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
				THEN p.SendToClientManager END DESC,
	CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
				THEN p.SendViaService END ASC,
		  CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
				THEN p.SendViaService END DESC,
	CASE WHEN @SortBy = 0
				THEN p.ProcessFlowID END DESC
	OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
END
GO