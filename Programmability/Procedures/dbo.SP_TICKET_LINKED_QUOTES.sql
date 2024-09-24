SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TICKET_LINKED_QUOTES]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@RoleID AS INT,      
@UserID AS INT,
@TicketID int
)
AS
BEGIN
--Created by : MUBIN SAIYED
--Created date : 23/09/2024	
--Modified by : 	
--Last modified : 
--Comments    : 

SElect DISTINCT
qt.DocID,
qt.Company EntityName,
isnull(qt.EntFirstName,'')+' '+isnull(qt.EntSurname,'') ContactName,
qt.DateCreated,
qt.DateCompleted DocDate,
qt.DocStatus [Status],
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = qt.DocStatusID AND isListStatus = 1 AND ClassType = 'QuoteStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = qt.DocStatusID AND isListStatus = 1 AND ClassType = 'QuoteStatus'),'#000000')) as StatusColour,
			qt.TotalExcl,
			qt.TotalIncl
into #QuoteList From V_QUOTE_LIST qt
where qt.TicketID=@TicketID

Declare @Count int=0
set @Count = (select COUNT(DocID) from #QuoteList)

select @Count [RowCount],* from #QuoteList
order by
CASE WHEN @SortBy = 0 AND @SortOrder = 'asc'
THEN DocID END ASC,
  CASE WHEN @SortBy = 0 AND @SortOrder = 'desc'
THEN DocID END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'
THEN EntityName END ASC,
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'
THEN EntityName END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'
THEN ContactName END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN ContactName END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN DateCreated END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN DateCreated END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN DocDate END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN DocDate END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'
THEN Status END ASC,
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'
THEN Status END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'
THEN TotalExcl END ASC,
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'
THEN TotalExcl END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'
THEN TotalIncl END ASC,
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'
THEN TotalIncl END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO