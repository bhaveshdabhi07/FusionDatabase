SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_API_Messaging]
@Start AS BIGINT,    
@Length AS BIGINT,    
@SortBy as int ,    
@SortOrder as Nvarchar(max),    
@RoleID AS INT,    
@UserID AS INT,
@StartDate as datetime = null,
@EndDate as datetime = null,
@Sent as BIT = null,
@ToAddress as VARCHAR(100) = null,
@FromDocType as VARCHAR(100) = null,
@IDs as Nvarchar(max)
AS
--Created by   : Dylan
--Created Date : 2022/08/01 13:54
Begin

if @Length = -1 Set @Length = 2147483647


Declare @Count int=0   
SELECT * into #Messaging from
(SELECT 
    M.MessagingID,
    M.DateCreated Date,
    M.SendTo,
	M.FromDocType,
	M.IsSent,
	'M' as Type,
	(CASE WHEN M.SendSMS = 1 THEN M.MessageBody ELSE M.MessageSubject END) as MessageSubject,
	ISNULL(M.SendSMS,0) as IsSMS
FROM Messaging M
WHERE (@Sent = 0 AND ISNULL(M.IsSent,0) = 0)
    AND ((@StartDate is null and  @EndDate is null) or (CAST(M.DateCreated as date) >= CAST(@StartDate as date) AND CAST(M.DateCreated as date) <= CAST(@EndDate as date)))
    AND (@ToAddress is null or M.SendTo LIKE '%' + @ToAddress + '%')
    AND (@FromDocType is null or M.FromDocType LIKE '%' + @FromDocType + '%')

UNION ALL

SELECT 
    MA.MessagingID,
    MA.LastAttemptDate Date,
    MA.SendTo,
	MA.FromDocType,
	MA.IsSent,
	'MA' as Type,
	(CASE WHEN MA.SendSMS = 1 THEN MA.MessageBody ELSE MA.MessageSubject END) as MessageSubject,
	ISNULL(MA.SendSMS,0) as IsSMS
FROM Messaging_Archive MA
WHERE @Sent = 1
    AND ((@StartDate is null and  @EndDate is null) or (CAST(MA.LastAttemptDate as date) >= CAST(@StartDate as date) AND CAST(MA.LastAttemptDate as date) <= CAST(@EndDate as date)))
    AND (@ToAddress is null or  MA.SendTo LIKE '%' + @ToAddress + '%')
    AND (@FromDocType is null or MA.FromDocType LIKE '%' + @FromDocType + '%')
	) ms

set @Count = (select COUNT(MessagingID) from #Messaging) 
    
select @Count [RowCount],* from #Messaging q    
order by     
CASE WHEN @SortBy = 0 AND @SortOrder is null    
THEN Date END desc,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'    
THEN FromDocType END ASC,    
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'    
THEN FromDocType END DESC,   
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'    
THEN MessageSubject END ASC,    
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'    
THEN MessageSubject END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'    
THEN Date END ASC,    
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'    
THEN Date END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'    
THEN IsSent END ASC,    
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'    
THEN IsSent END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'    
THEN SendTo END ASC,    
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'    
THEN SendTo END DESC
OFFSET     @Start ROWS       -- skip 10 rows    
FETCH NEXT @Length ROWS ONLY    
End
GO