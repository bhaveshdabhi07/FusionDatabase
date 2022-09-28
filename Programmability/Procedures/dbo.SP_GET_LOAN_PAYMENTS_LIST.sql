SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LOAN_PAYMENTS_LIST]
@Start AS BIGINT,    
@Length AS BIGINT,    
@SortBy as int ,    
@SortOrder as Nvarchar(max),
@LiabilityID bigint
AS

if @Length = -1 Set @Length = 9223372036854775807      
Declare @Count int=0   

Select 
	DM.DocNo,
	DM.DateCompleted as [DocumentDate],
	DM.Descr as [Description],
	DM.DocStatus,
	Convert(decimal(18,2),DD.TotalExVAT) as [TotalExVAT]
	into #PaymentMaster
From Debtor_Master DM
Left Join (Select
				SUM(PriceEx * QTY) as [TotalExVAT],
				DocID
			From DEBTOR_DETAIL
			Group By DocID) DD
ON DM.DocID = DD.DocID
Where DM.DocType = 'Payment Receipt'
AND DM.DocStatus = 'Completed'
AND DM.LiabilityID = @LiabilityID


    
set @Count = (select COUNT(DocNo) from #PaymentMaster) 
    
select @Count [RowCount],* from #PaymentMaster q    
order by    
CASE WHEN @SortBy = 0 AND @SortOrder is null    
THEN DocNo END DESC,    
CASE WHEN @SortBy = 0 AND @SortOrder = 'asc'    
THEN DocNo END ASC,    
  CASE WHEN @SortBy = 0 AND @SortOrder = 'desc'    
THEN DocNo END DESC,   
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'    
THEN DocumentDate END ASC,    
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'    
THEN DocumentDate END DESC,   
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'    
THEN Description END ASC,    
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'    
THEN Description END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'    
THEN DocStatus END ASC,    
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'    
THEN DocStatus END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'    
THEN TotalExVAT END ASC,    
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'    
THEN TotalExVAT END DESC
OFFSET     @Start ROWS       -- skip 10 rows    
FETCH NEXT @Length ROWS ONLY
GO