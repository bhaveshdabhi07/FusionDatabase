SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GET_LOAN_INTEREST_HISTORY]
@Start AS BIGINT,    
@Length AS BIGINT,    
@SortBy as int ,    
@SortOrder as Nvarchar(max),
@DocID as Bigint
AS

if @Length = -1 Set @Length = 9223372036854775807      
Declare @Count int=0   
Declare @StartDate datetime
set @StartDate = (select OriginalStartDate from LIABILITY_MASTER where DocID = @DocID)

Select 
	LSL.ID,
	LSL.EffectiveDate,
	LSL.InterestRate,
	LSL.DateCreated,
	u.FirstName + ' ' + u.Surname as UserName
into #LogMaster
From AccInterest LSL
left join Users u on LSL.CreatedBy = u.UserID
where CAST(LSL.EffectiveDate as date) >= CAST(@StartDate as date)

set @Count = (select COUNT(ID) from #LogMaster) 
    
select @Count [RowCount],* from #LogMaster q    
order by    
CASE WHEN @SortBy = 0 AND @SortOrder is null    
THEN DateCreated END DESC,    
CASE WHEN @SortBy = 0 AND @SortOrder = 'asc'    
THEN EffectiveDate END ASC,    
  CASE WHEN @SortBy = 0 AND @SortOrder = 'desc'    
THEN EffectiveDate END DESC,   
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'    
THEN InterestRate END ASC,    
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'    
THEN InterestRate END DESC,   
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'    
THEN DateCreated END ASC,    
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'    
THEN DateCreated END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'    
THEN UserName END ASC,    
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'    
THEN UserName END DESC
OFFSET     @Start ROWS       -- skip 10 rows    
FETCH NEXT @Length ROWS ONLY   
GO