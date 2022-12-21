SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LOAN_SCHEDULE_LIST]
@Start AS BIGINT,    
@Length AS BIGINT,    
@SortBy as int ,    
@SortOrder as Nvarchar(max),
@DocID bigint,
@Type int = null,
@AtDate as datetime = null
AS

if @Length = -1 Set @Length = 9223372036854775807      
Declare @Count int=0   

Select 
	LS.LineID,
	LS.SchedDate as [ScheduleDate],
	(CASE WHEN LS.Type = 1 THEN 'Loan Drawings' + ' | ' + CONVERT(varchar,LD.DateCreated,103) + ' | ' + FORMAT(LD.DrawdownValue,'N')
	WHEN LS.Type = 2 THEN LF.Description + (CASE WHEN l.Value IS NOT NULL THEN (' | ' + l.Value) ELSE '' END) + ' | ' + CONVERT(varchar,LF.EffectiveDate,103) + ' | ' + FORMAT(LF.Amount,'N')
	ELSE 'Monthly Transactions' END) as Description,
	Convert(decimal(18,2),LS.IntValue) as [IntValue],
	Convert(decimal(18,2),LS.CapitalValue) as [CapitalValue],
	Convert(decimal(18,2),LS.Balance) as [Balance],
	Convert(decimal(18,2),LS.MonthlyValue) as [MonthlyValue],
	LS.[Type]
into #ScheduleMaster
From LIABILITY_SCHEDULE LS
left join LIABILITY_DRAWDOWN LD on LS.LinkID = LD.LineID AND LS.Type = 1
left join LIABILITY_FEES LF on LS.LinkID = LF.LineID AND LS.Type = 2
left join Lookup l on LF.FeeTypeID = l.LookupID
Where LS.DocID = @DocID
AND (@Type IS NULL OR (@Type = 1 AND CAST(LS.SchedDate as date) <= CAST(@AtDate as date)) OR
(@Type = 2 AND CAST(LS.SchedDate as date) > CAST(@AtDate as date)))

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