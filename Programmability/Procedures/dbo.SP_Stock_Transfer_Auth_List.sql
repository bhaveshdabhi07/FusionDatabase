SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Stock_Transfer_Auth_List] (
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@UserID int
)
AS

---------------------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	21/08/2020
--Modified By	:	Mubin Saiyed
--Modified Date	:	09/09/2020
--Comments		:	Added Pagination 
------------------------------------

/*
DECLARE @UserID int
SET @UserID = 1
*/

SELECT  *
FROM  (Select 
	ROW_NUMBER() OVER (order by DocID) AS 'RowNumber',
	Count(*) Over() as 'RowCount',
	ISNULL(EM.DocID,0) as [DocID],
	ISNULL(EM.ExpenditureManifestID,DocNo) as [DocNo],
	ISNULL(L.Value,'') as [Division],
	ISNULL(LL.Value,'') as [Container],
	ISNULL(CAST(EM.DateCreated as date),'') as [Date],
	ISNULL(E.Company,'') as Company,
	ISNULL(EM.ClientPO,'') as [Ref],
	ISNULL(EM.StockCode,'') as [Code],
	ISNULL(EM.StockDescription,'') as [Description],
	ISNULL(EM.Qty,0) as [QTY]
From Expenditure_Master EM
Left Join Users U
ON EM.ToContainerID = U.DefaultContainerID
Left Join LinkLookup LL
ON U.DefaultContainerID = LL.LinkLookupID
Left Join Lookup L
ON EM.DivisionID = L.LookupID
Left Join Entity E
ON EM.ClientID = E.EntityID
Where 
U.UserID = @UserID AND 
DocType = 'Stock Transfer'
AND DocStatus IN ('In Transit','Completed')
AND ISNULL(EM.isAccepted,0) = 0
AND ISNULL(EM.isRejected,0) = 0
) A
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1)
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN DocNo END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN DocNo END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN Division END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN Division END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN Container END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN Container END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN Date END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN Date END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN Company END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN Company END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
            THEN Ref END ASC,
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
            THEN Ref END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
            THEN Code END ASC,
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
            THEN Code END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
            THEN Description END ASC,
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
            THEN Description END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
            THEN QTY END ASC,
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
            THEN QTY END DESC,
CASE WHEN @SortBy = 0  
            THEN DocID END DESC
GO