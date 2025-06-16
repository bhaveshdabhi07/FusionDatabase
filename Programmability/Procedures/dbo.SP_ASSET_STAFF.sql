SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_ASSET_STAFF](
@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@AssetID as int
)
AS
BEGIN
Declare @Count int
set @Count = (SELECT
		Count(PA.StaffAssetID)
FROM StaffAsset PA WITH(NOLOCK)
LEFT JOIN AccAsset AA WITH(NOLOCK) ON AA.AssetID = PA.AssetID
LEFT JOIN (SELECT StaffID, FirstName, Surname, StaffNum FROM Staff) P ON PA.StaffID = P.StaffID
WHERE PA.AssetID = @AssetID)


SELECT
	@Count [RowCount],
	PA.StaffAssetID,
	ISNULL(P.Firstname,'') + ' ' + ISNULL(P.Surname,'') AS [StaffName],
	ISNULL(P.StaffNum,'') AS [StaffNumber],
	CONVERT(VARCHAR, PA.StartDate, 111) as [DateOut],
	CONVERT(VARCHAR, PA.EndDate, 111) as [DateIn],
	Convert(VARCHAR, CAST(AA.Cost as MONEY),1) as [Cost],
	PA.Notes
FROM StaffAsset PA WITH(NOLOCK)
LEFT JOIN AccAsset AA WITH(NOLOCK) ON AA.AssetID = PA.AssetID
LEFT JOIN (SELECT StaffID, FirstName, Surname, StaffNum FROM Staff) P ON PA.StaffID = P.StaffID
WHERE PA.AssetID = @AssetID
ORDER BY ISNULL(P.Firstname,'') + ' ' + ISNULL(P.Surname,'') ASC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
END
GO