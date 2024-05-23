SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
/*
	Created by			:	Werner Feyerabend
	Created date		:	2024/05/21 21:21
	Last modified by	:	Werner Feyerabend
	Last modified		:	2024/05/21 21:21
	Changes				:	Complete rewrite of SP_Skills_Pivot_Export
*/

CREATE PROCEDURE [dbo].[SP_Skills_Pivot_Export]
(
	@StaffIDs nvarchar(MAX)
)
AS

SELECT 	
	ISNULL(MapUKS2.Ranking, 0) AS [Order],
	S.StaffID,
	StaffNum AS [StaffNo],
	CONCAT(S.Firstname, ' ', S.Surname) AS StaffName,
	DIV.[Value] AS [Division],
	BU.[Value] AS [BusinessUnit],
	PR.[Value] AS Province,
	UKS.[Value] AS [SkillName],
	UKS2.[Value] AS [SkillType],
	MapUKS2.ClassMap AS [SkillClass], 
	US.[Days] AS [Days]
FROM Staff S
LEFT JOIN (SELECT Class, [Value], LookupID FROM Lookup) DIV
	ON S.DepartmentID = DIV.LookupID
		AND Div.Class = 'Divisions'
LEFT JOIN (SELECT Class, [Value], LookupID FROM Lookup) BU
	ON S.JobDepartment = BU.LookupID
		AND BU.Class = 'jobdepartment'
CROSS APPLY 
(
	SELECT 
		CASE 
            WHEN ISNUMERIC(S.[location]) = 1 
			THEN CONVERT(int, S.[location]) 
            ELSE NULL 
        END AS intLocation
) AS IL
LEFT JOIN (SELECT [Value], LookupID FROM Lookup) PR
	ON IL.intLocation = PR.LookupID
LEFT JOIN
(
	SELECT
		StaffID,
		SkilltypeID,
		CASE
			WHEN COUNT(FromDate) = 0 
			OR COUNT(ToDate) = 0
			THEN 0
			ELSE
			SUM(DATEDIFF(DAY, FromDate, ToDate) + 1)
		END AS [Days]
	FROM UserSkill
	GROUP BY StaffID, SkillTypeID
) US
	ON US.StaffID = S.StaffID
LEFT JOIN (SELECT [Value], LookupID, TempID FROM Lookup) UKS
	ON UKS.LookupID = US.SkillTypeID
LEFT JOIN 
(
	SELECT 	
		Class,
		[Value], 
		LookupID 
	FROM Lookup L
	WHERE L.Class IN
	(
		'CertificationType',
		'InternalTraining',
		'KeySkillType',
		'QualificationType',
		'VerticalBusiness'
	)
) UKS2
	ON UKS2.LookupID = UKS.TempID
	AND UKS.TempID IS NOT NULL
LEFT JOIN 
(
	VALUES
		('KeySkillType', 'Key Skill', 3),
		('InternalTraining', 'Internal Training', 5),
		('CertificationType', 'Certification', 1),
		('QualificationType', 'Qualification', 2),
		('VerticalBusiness', 'Business Skill', 4)
) AS MapUKS2 (Class, ClassMap, Ranking)
	ON UKS2.Class = MapUKS2.Class
WHERE US.StaffID IS NOT NULL
ORDER BY StaffID, [Order]
--AND US.[Days] <> 0
--AND US.[Days] > 0
GO