SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_AssetList]
(
@Start AS INT,
@Length AS INT,
@AssetCodeArray AS VARCHAR(8000),
@SerialNo AS VARCHAR(8000),
@CompanyIDArray AS VARCHAR(8000),
@ProjectIDArray AS VARCHAR(8000),
@AssetIDArray AS VARCHAR(8000),
@CustomerClientID AS INT,
@StatusID AS INT,
@UserID AS INT,
@RoleID AS INT,
@SortBy as int ,
@SortOrder as varchar(4),
@PageType as varchar(50),
@Additional1Array AS VARCHAR(8000),
@Additional2 AS VARCHAR(8000),
@AssetTypeIds AS VARCHAR(8000),
@AssetStatusIDs AS VARCHAR(8000),
@LinkedStaffIds AS VARCHAR(8000),
@Additional3Ids AS VARCHAR(8000),
@Additional4 AS VARCHAR(8000),
@Additional5 AS VARCHAR(8000),
@SalesRegionIDs AS VARCHAR(8000)
)
AS
BEGIN
SELECT * FROM (SELECT ROW_NUMBER() OVER (order by AA.AssetID) AS 'RowNumber',COUNT(*) OVER () AS 'RowCount', AA.AssetID, E.Company, (ISNULL(EC.FirstName, '') + ' ' + ISNULL(EC.Surname, '')) Contact,
P.ProjectName [Project], ACS.StockCode [AssetCode], AA.SerialNo, SL.Value [Status],SL.LookupID [StatusID], ATL.Value [AssetType], DL.Value [Divison],AA.Cost , AA.GPSLocation,
AA.Description,Adi1.Value as Additional1Name,AA.Additional2,ST.Value StockSubType,SST.Value StockSubSubType,
LS.LinkedStaff,Adi3.Value as Additional3Name,AA.Additional4,AA.Additional5,AA.SalesRegionID,SR.Value [SalesRegionName]
FROM AccASSET AA
LEFT JOIN AccStock ACS ON AA.StockID = ACS.StockID
LEFT JOIN [Lookup] SL ON AA.StatusID = SL.LookupID
LEFT JOIN [Lookup] ATL ON AA.AssetTypeID = ATL.LookupID
LEFT JOIN [Lookup] DL ON AA.DivisionID = DL.LookupID
LEFT JOIN [Lookup] Adi1 ON AA.Additional1 = Adi1.LookupID
LEFT JOIN [LinkLookup] ST ON ACS.SubTypeID = ST.LinkLookupID
LEFT JOIN [SubLinkLookup] SST ON ACS.SubLinkLookupID = SST.SubLinkLookupID
OUTER APPLY (Select TOP 1 EntityID, EntityContactID, ProjectID FROM ProjectAsset  WHERE AssetID = AA.AssetID) PA
LEFT JOIN Entity E ON PA.EntityID = E.EntityID
LEFT JOIN EntityContact EC ON PA.EntityContactID = EC.EntityContactID
LEFT JOIN Projects P ON PA.ProjectID = P.ProjectID
LEFT JOIN [Lookup] SR ON AA.SalesRegionID = SR.LookupID
LEFT JOIN (
        SELECT 
            sa.AssetID,
            LinkedStaff = STUFF((
                SELECT DISTINCT 
                    ', ' + CAST(CONCAT(s.Firstname, ' ') + ISNULL(s.Surname, '') + '~' + ISNULL(s.StaffPicture, '') AS VARCHAR(MAX))
                FROM StaffAsset sa2
                JOIN Staff s ON sa2.StaffID = s.StaffID
                WHERE sa2.AssetID = sa.AssetID
                FOR XML PATH(''), TYPE
            ).value('.', 'NVARCHAR(MAX)'), 1, 2, ' ')
        FROM StaffAsset sa
        GROUP BY sa.AssetID
    ) LS ON LS.AssetID = AA.AssetID
LEFT JOIN [Lookup] Adi3 ON AA.Additional3 = Adi3.LookupID
WHERE (@SerialNo IS NULL OR AA.SerialNo LIKE '%'+ @SerialNo +'%') AND
(@AssetCodeArray = '0' OR  CharIndex( ',' + convert(varchar,AA.StockID) +',' ,  ',' + @AssetCodeArray + ',') > 0) AND
(@ProjectIDArray = '0' OR  CharIndex( ',' + convert(varchar,PA.ProjectID) +',' ,  ',' + @ProjectIDArray + ',') > 0) AND
(@CompanyIDArray = '0' OR  CharIndex( ',' + convert(varchar,PA.EntityID) +',' ,  ',' + @CompanyIDArray + ',') > 0)AND
(@AssetIDArray = '0' OR  CharIndex(',' + convert(varchar,AA.AssetID) +',' ,  ',' + @AssetIDArray + ',') > 0) AND 
(@Additional1Array = '0' OR  CharIndex(',' + convert(varchar,AA.Additional1) +',' ,  ',' + @Additional1Array + ',') > 0) AND
(@AssetTypeIds = '0' OR  CharIndex(',' + convert(varchar,AA.AssetTypeID) +',' ,  ',' + @AssetTypeIds + ',') > 0) AND
(@AssetStatusIDs = '0' OR  CharIndex(',' + convert(varchar,AA.StatusID) +',' ,  ',' + @AssetStatusIDs + ',') > 0) AND
(@Additional2 IS NULL OR AA.Additional2 LIKE '%'+@Additional2+'%') and
(@Additional3Ids = '0' OR  CharIndex(',' + convert(varchar,AA.Additional3) +',' ,  ',' + @Additional3Ids + ',') > 0)  
AND
(@Additional4 IS NULL OR AA.Additional4 LIKE '%'+@Additional4+'%') and
(@Additional5 IS NULL OR AA.Additional5 LIKE '%'+@Additional5+'%') and
(
    @LinkedStaffIds = '0' 
    OR EXISTS (
        SELECT 1 
        FROM StaffAsset SA 
        WHERE SA.AssetID = AA.AssetID
        AND CHARINDEX(',' + CAST(SA.StaffID AS VARCHAR) + ',', ',' + @LinkedStaffIds + ',') > 0
    )
)
AND (@CustomerClientID = 0 OR  E.EntityID = @CustomerClientID) AND (@StatusID = 0 OR  AA.StatusID = @StatusID)
AND (@SalesRegionIDs = '0' OR  CharIndex(',' + convert(varchar,AA.SalesRegionID) +',' ,  ',' + @SalesRegionIDs + ',') > 0)) A
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1)
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN Company END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN Company END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN Contact END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN Contact END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN Project END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN Project END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN AssetCode END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN AssetCode END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN SerialNo END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN SerialNo END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
            THEN Status END ASC,
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
            THEN Status END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
            THEN AssetType END ASC,
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
            THEN AssetType END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
            THEN Divison END ASC,
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
            THEN Divison END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
            THEN GPSLocation END ASC,
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
            THEN GPSLocation END DESC,
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
            THEN Cost END ASC,
      CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
            THEN Cost END DESC,
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
            THEN Description END ASC,
      CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
            THEN Description END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'
            THEN Additional1Name END ASC,
      CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'
            THEN Additional1Name END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'
            THEN Additional2 END ASC,
      CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'
            THEN Additional2 END DESC,
CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'
            THEN StockSubType END ASC,
      CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'
            THEN StockSubType END DESC,
CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'
            THEN StockSubSubType END ASC,
      CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'
            THEN StockSubSubType END DESC,
CASE WHEN @SortBy = 20 AND @SortOrder = 'ASC'
            THEN SalesRegionName END ASC,
      CASE WHEN @SortBy = 20 AND @SortOrder = 'DESC'
            THEN SalesRegionName END DESC,
CASE WHEN @SortBy = 0  
            THEN AssetID END DESC


Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType=@PageType and isListStatus=1 and isnull(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType=@PageType and isListStatus=1 and isnull(isHidden,0) = 0
END

select SL.LookupID as StatusID,SL.Value as Status,ISNULL(SLCOUNT.StatusCount, 0) as Count,REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from Lookup SL
INNER JOIN @StatusViewColumn SVC
ON SL.LookupID = SVC.StatusID
lEFT JOIN (SELECT SL.LookupID,SL.Value,Count(SL.LookupID) as StatusCount
FROM AccASSET AA
LEFT JOIN AccStock ACS ON AA.StockID = ACS.StockID
LEFT JOIN [Lookup] SL ON AA.StatusID = SL.LookupID
LEFT JOIN [Lookup] ATL ON AA.AssetTypeID = ATL.LookupID
LEFT JOIN [Lookup] DL ON AA.DivisionID = DL.LookupID
OUTER APPLY (Select TOP 1 EntityID, EntityContactID, ProjectID FROM ProjectAsset  WHERE AssetID = AA.AssetID) PA
LEFT JOIN Entity E ON PA.EntityID = E.EntityID
LEFT JOIN EntityContact EC ON PA.EntityContactID = EC.EntityContactID
LEFT JOIN Projects P ON PA.ProjectID = P.ProjectID
WHERE (@SerialNo IS NULL OR AA.SerialNo LIKE '%'+ @SerialNo +'%') AND
(@AssetCodeArray = '0' OR  CharIndex( ',' + convert(varchar,AA.StockID) +',' ,  ',' + @AssetCodeArray + ',') > 0) AND
(@ProjectIDArray = '0' OR  CharIndex( ',' + convert(varchar,PA.ProjectID) +',' ,  ',' + @ProjectIDArray + ',') > 0) AND
(@CompanyIDArray = '0' OR  CharIndex( ',' + convert(varchar,PA.EntityID) +',' ,  ',' + @CompanyIDArray + ',') > 0)AND
(@AssetIDArray = '0' OR  CharIndex(',' + convert(varchar,AA.AssetID) +',' ,  ',' + @AssetIDArray + ',') > 0) AND
(@AssetStatusIDs = '0' OR  CharIndex(',' + convert(varchar,AA.StatusID) +',' ,  ',' + @AssetStatusIDs + ',') > 0) AND
(@AssetTypeIds = '0' OR  CharIndex(',' + convert(varchar,AA.AssetTypeID) +',' ,  ',' + @AssetTypeIds + ',') > 0) AND
(@CustomerClientID = 0 OR  E.EntityID = @CustomerClientID) --AND (@StatusID = 0 OR  AA.StatusID = @StatusID)
AND (
    @LinkedStaffIds = '0' 
    OR EXISTS (
        SELECT 1 
        FROM StaffAsset SA 
        WHERE SA.AssetID = AA.AssetID
        AND CHARINDEX(',' + CAST(SA.StaffID AS VARCHAR) + ',', ',' + @LinkedStaffIds + ',') > 0
    )
)
Group by SL.LookupID,SL.Value) SLCOUNT
ON SL.LookupID=SLCOUNT.LookupID
where SL.Class='assetstatus'
ORDER BY Position

END
GO