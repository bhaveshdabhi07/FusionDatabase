SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LOAN_INTEREST_LOG_LIST]
@Start AS BIGINT,    
@Length AS BIGINT,    
@SortBy as int ,    
@SortOrder as Nvarchar(max),
@DocID as Bigint
AS

if @Length = -1 Set @Length = 9223372036854775807      
Declare @Count int=0   

Select 
	LSL.InterestLogID,
	LSL.Date as [Date],
	LSL.OldInterestRate,
	LSL.NewInterestRate,
	u.FirstName + ' ' + u.Surname as UserName
into #LogMaster
From LIABILITY_INTEREST_LOG LSL
join Users u on LSL.UserID = u.UserID
where LSL.DocID = @DocID

set @Count = (select COUNT(InterestLogID) from #LogMaster) 
    
select @Count [RowCount],* from #LogMaster q    
order by    
CASE WHEN @SortBy = 0 AND @SortOrder is null    
THEN Date END DESC,    
CASE WHEN @SortBy = 0 AND @SortOrder = 'asc'    
THEN Date END ASC,    
  CASE WHEN @SortBy = 0 AND @SortOrder = 'desc'    
THEN Date END DESC,   
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'    
THEN OldInterestRate END ASC,    
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'    
THEN OldInterestRate END DESC,   
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'    
THEN NewInterestRate END ASC,    
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'    
THEN NewInterestRate END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'    
THEN UserName END ASC,    
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'    
THEN UserName END DESC
OFFSET     @Start ROWS       -- skip 10 rows    
FETCH NEXT @Length ROWS ONLY   
GO