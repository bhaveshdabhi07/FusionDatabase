SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_ProjectTeams]
AS


SET NOCOUNT ON

DECLARE @CurrentTeamID AS INT
DECLARE @LastTeamID AS INT
CREATE TABLE #TempTeam
(
	ProjectID INT,
	TeamID INT,
	StaffID INT,
	List VARCHAR(8000)
)

INSERT INTO #TempTeam(StaffID)
SELECT StaffID FROM ProjectTeamMembers

SET @CurrentTeamID = 0
SET @LastTeamID = (SELECT MAX(TeamID) FROM ProjectTeamMembers)
WHILE @CurrentTeamID < @LastTeamID
BEGIN
	SET @CurrentTeamID = (SELECT MIN(TeamID) FROM ProjectTeamMembers WHERE TeamID > @CurrentTeamID)
	UPDATE #TempTeam
	SET List  = ISNULL(List,'') + ISNULL(S.FirstName,'') + ' ' + ISNULL(S.Surname,'') + ', '
	FROM #TempTeam TT
	LEFT JOIN STAFF S
	ON TT.StaffID = S.StaffID
	WHERE TT.TeamID = @CurrentTeamID
END
DELETE FROM #TempTeam WHERE LIST IS NULL
UPDATE #TempTeam
SET LIST = LEFT(List, Len(List)-1)
SELECT * FROM #TempTeam
GO