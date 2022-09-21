SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LOAN_SCHEDULE_LIST]
@Start AS BIGINT,    
@Length AS BIGINT,    
@SortBy as int ,    
@SortOrder as Nvarchar(max),
@DocID bigint,
@Type int = null
AS

if @Length = -1 Set @Length = 9223372036854775807      
Declare @Count int=0   

Select 
	LS.LineID,
	LS.SchedDate as [ScheduleDate],
	Convert(decimal(18,2),LS.IntValue) as [IntValue],
	Convert(decimal(18,2),LS.CapitalValue) as [CapitalValue],
	Convert(decimal(18,2),LS.Balance) as [Balance],
	Convert(decimal(18,2),LS.MonthlyValue) as [MonthlyValue]
into #ScheduleMaster
From LIABILITY_SCHEDULE LS
Where LS.DocID = @DocID
AND (@Type IS NULL OR (@Type = 1 AND CAST(LS.SchedDate as date) <= CAST(GETDATE() as date)) OR
(@Type = 2 AND CAST(LS.SchedDate as date) > CAST(GETDATE() as date)))

set @Count = (select COUNT(LineID) from #ScheduleMaster) 
    
select @Count [RowCount],* from #ScheduleMaster q    
order by    
CASE WHEN @SortBy = 0 AND @SortOrder is null    
THEN ScheduleDate END,    
CASE WHEN @SortBy = 0 AND @SortOrder = 'asc'    
THEN ScheduleDate END ASC,    
  CASE WHEN @SortBy = 0 AND @SortOrder = 'desc'    
THEN ScheduleDate END DESC,   
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'    
THEN IntValue END ASC,    
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'    
THEN IntValue END DESC,   
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'    
THEN CapitalValue END ASC,    
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'    
THEN CapitalValue END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'    
THEN Balance END ASC,    
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'    
THEN Balance END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'    
THEN MonthlyValue END ASC,    
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'    
THEN MonthlyValue END DESC
OFFSET     @Start ROWS       -- skip 10 rows    
FETCH NEXT @Length ROWS ONLY   
GO