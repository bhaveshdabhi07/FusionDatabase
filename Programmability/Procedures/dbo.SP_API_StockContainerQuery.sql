SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_API_StockContainerQuery]
(
@UserID Bigint, @FilterStockContainerID  bigint, @FilterStockContainer  Varchar(4000), @FilterDivisionID bigint, @FilterDivision varchar(4000), @FilterLocationID Bigint, @FilterLocation Varchar(4000)
)
AS

--Created by : Hal Fynn
--Created date : 2018/06/06 17:32
--Last modified by : Hal Fynn
--Last modified : 2018/06/07 08:37

SELECT
LL.LinkLookupID as [StockContainerID],
'2000/01/01' as [DateCreated],
'2000/01/01' as [DateLastEdited],
LL.Value as [StockContainer],
LL.Comments,
LL.LinkedTo as [DivisionID],
LDiv.Value as [Division],
LL.LocationID as [LocationID],
LLoc.Value as [Location],
LL.LinkedTo2 as [ReportCategoryID],
LRC.value as [ReportCategory]
FROM LinkLookup LL
LEFT JOIN Lookup LDiv
ON LL.LinkedTo = LDiv.LookupID
LEFT JOIN Lookup LRC
ON LL.LinkedTo2 = LRC.LookupID
LEFT JOIN Lookup LLoc
ON LL.LocationID = LLoc.LookupID
WHERE LL.Class Like 'StockContainer'
AND isnull(LL.InActive ,0) = 0
AND LL.LinkedTo  in ( SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)

AND ( LL.LinkLookupID =@FilterStockContainerID OR isnull(@FilterStockContainerID,0) = 0  )
AND ( LL.value like '%' + @FilterStockContainer + '%' OR isnull(@FilterStockContainer,'') = '' )

AND ( LL.LocationID  =@FilterLocationID OR isnull(@FilterLocationID,0) = 0  )
AND ( LLoc.value like '%' + @FilterLocation + '%' OR isnull(@FilterLocation,'') = '' )

AND ( LL.LinkedTo   =@FilterDivisionID OR isnull(@FilterDivisionID,0) = 0  )
AND ( LDiv.value like '%' + @FilterDivision + '%' OR isnull(@FilterDivision,'') = '' )
GO