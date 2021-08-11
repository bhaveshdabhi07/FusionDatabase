SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_EntityGroup]
AS


SET NOCOUNT ON

DECLARE @CurrentGroupID as int
DECLARE @LastGroupID as int
CREATE TABLE #Temp 
(
EntityID int,
GroupList Varchar(8000)
)

INSERT INTO #Temp(Entityid)
SELECT  EntityID FROM Entity

SET @CurrentGroupID = 0
SET @LastGroupID = (SELECT max(LookupID) FROM Lookup where class = 'group')
WHILE @CurrentGroupID < @LastGroupID
BEGIN
	SET @CurrentGroupID = (SELECT min(LookupID) FROM Lookup where class = 'group' AND LookupID > @CurrentGroupID)
	UPDATE #Temp
	SET Grouplist = isnull(Grouplist,'') + L.Value + ', ' 
	FROM #Temp T
	LEFT JOIN EntityGroup EG
	ON T.EntityID = EG.EntityID
	LEFT JOIN Lookup L 
	ON EG.GroupID = L.LookupID
	WHERE EG.GroupID = @CurrentGroupID
END
DELETE FROM #Temp where Grouplist is null
UPDATE #Temp 
SET Grouplist = left(grouplist,len(grouplist)-1)
SELECT * FROM #Temp
GO