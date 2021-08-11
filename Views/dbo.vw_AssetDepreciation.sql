SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE View [dbo].[vw_AssetDepreciation]
as

SELECT Distinct
StockCode as [Code],
L.Value as [Type],
isnull(AM.MAinAssetSN, A.SerialNo ) as [Main Asset Serial No.],
ld.value as [Division] ,[Status],
LRC.Value as [Report Category],
convert(Varchar,ActualDateAcquired,111) as [Acquired],
	convert(Varchar,DateAquired,111) as [Depr. Start],
	Lifespan as [Lifespan], 
	DepType as [Depreciation Type], 
	 UC.Username AS [Created By]--,datediff (day,  getdate(),AD.SchedDate),AD.SchedDate
FROM AccAssetDetail AD
LEFT JOIN (SELECT DepExpense, AssetID, SchedDate FROM AccAssetDetail) AD2
ON AD.AssetID = AD2.AssetID  AND AD2.SchedDate <=  AD.SchedDate
LEFT JOIN AccASSET A
ON AD.AssetID = A.AssetID
LEFT JOIN (SELECT StockID, StockCode, StockDescription,StockType, SubTypeID FROM AccStock WITH(NOLOCK)) STK
	ON A.StockID = Stk.Stockid
	LEFT JOIN (SELECT * FROM AccASSETLINK ) AL
	ON A.AssetID = al.SubAssetID 
LEFT JOIN (SELECT AssetID, SerialNo as [MainAssetSN] FROM AccASSET ) AM
	ON AL.MainAssetID = AM.AssetID 
LEFT JOIN (SELECT LookupID, value FROM Lookup WITH(NOLOCK)) ld
	ON ld.LookupID = A.DivisionID
	LEFT JOIN Lookup LRC
	ON A.ReportCategoryID = LRC.Lookupid
	LEFT JOIN (SELECT LookupID, Value as [Status] FROM Lookup WITH(NOLOCK) WHERE Class LIKE 'assetstatus') las
	ON las.lookupID = A.StatusID
	LEFT JOIN USers UC
	On UC.userID = A.CreatedBy
	LEFT JOIN (SELECT LookupID, Value FROM Lookup WITH(NOLOCK)) L 
	ON STK.StockType = L.Lookupid
WHERE   (datediff (day,  getdate(),AD.SchedDate)  < 31 or  datediff (day, getdate(),AD.SchedDate) <61) and (AD.SchedDate >(DATEADD(day, -1, GetDate())))
GROUP BY AD.AssetDetailID, AD.SchedDate, AD.Units, AD.DepRate, AD.DepExpense,StockCode , A.SerialNo,AM.MAinAssetSN,ld.value  ,[Status],
LRC.Value ,ActualDateAcquired,DateAquired,Lifespan ,DepType,UC.Username ,L.Value
--ORDER BY AD.SchedDate

GO