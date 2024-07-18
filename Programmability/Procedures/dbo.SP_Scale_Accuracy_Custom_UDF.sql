SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
-- Premier scale Accuracy content table

CREATE PROCEDURE [dbo].[SP_Scale_Accuracy_Custom_UDF]
(
	@DocID int,				--MachineConfigID 
	@DocType varchar
)
AS

BEGIN

------------Test variables:
/*
DECLARE 
	@MachineID int = 2092,
	@DocType varchar(32)

*/
----------------------------

DECLARE @MachineID int = @DocID

SELECT
	ValueOfLoad.ValueOfLoad,
	IndicationFound.IndicationFound,
	Variance.Variance,
	IndicationLeft.IndicationLeft,
	CustomerVariance.CustomerVariance,
	Discrimination.Discrimination
FROM
(
	SELECT
		CFV.[Value] AS ValueOfLoad,
		ROW_NUMBER() OVER(PARTITION BY (SELECT NULL) ORDER BY CustomFieldValueID) AS RN
	FROM CustomFieldValues CFV
	LEFT JOIN CustomFields CF
		ON CFV.CustomFieldID = CF.CustomFieldID
	WHERE 
		CFV.EntityID = @MachineID
	AND	CF.GroupID = 26476
	AND CF.SubGroupID = 4471
) ValueOfLoad
LEFT JOIN
(
	SELECT 
		CFV.[Value] AS IndicationFound,
		ROW_NUMBER() OVER(PARTITION BY (SELECT NULL) ORDER BY CustomFieldValueID) AS RN
	FROM CustomFieldValues CFV
	LEFT JOIN CustomFields CF
		ON CFV.CustomFieldID = CF.CustomFieldID
	WHERE 
		CFV.EntityID = @MachineID
	AND	CF.GroupID = 26476
	AND CF.SubGroupID = 4472
) IndicationFound
	ON ValueOfLoad.RN = IndicationFound.RN
LEFT JOIN
(
	SELECT 
		CFV.[Value] AS Variance,
		ROW_NUMBER() OVER(PARTITION BY (SELECT NULL) ORDER BY CustomFieldValueID) AS RN
	FROM CustomFieldValues CFV
	LEFT JOIN CustomFields CF
		ON CFV.CustomFieldID = CF.CustomFieldID
	WHERE 
		CFV.EntityID = @MachineID
	AND	CF.GroupID = 26476
	AND CF.SubGroupID = 4473
) Variance
	ON ValueOfLoad.RN = Variance.RN
LEFT JOIN
(
	SELECT 
		CFV.[Value] AS IndicationLeft,
		ROW_NUMBER() OVER(PARTITION BY (SELECT NULL) ORDER BY CustomFieldValueID) AS RN
	FROM CustomFieldValues CFV
	LEFT JOIN CustomFields CF
		ON CFV.CustomFieldID = CF.CustomFieldID
	WHERE 
		CFV.EntityID = @MachineID
	AND	CF.GroupID = 26476
	AND CF.SubGroupID = 4474
) IndicationLeft
	ON ValueOfLoad.RN = IndicationLeft.RN
LEFT JOIN
(
	SELECT 
		CFV.[Value] AS CustomerVariance,
		ROW_NUMBER() OVER(PARTITION BY (SELECT NULL) ORDER BY CustomFieldValueID) AS RN
	FROM CustomFieldValues CFV
	LEFT JOIN CustomFields CF
		ON CFV.CustomFieldID = CF.CustomFieldID
	WHERE 
		CFV.EntityID = @MachineID
	AND	CF.GroupID = 26476
	AND CF.SubGroupID = 4475
) CustomerVariance
	ON ValueOfLoad.RN = CustomerVariance.RN
LEFT JOIN
(
	SELECT 
		CFV.[Value] AS Discrimination,
		ROW_NUMBER() OVER(PARTITION BY (SELECT NULL) ORDER BY CustomFieldValueID) AS RN
	FROM CustomFieldValues CFV
	LEFT JOIN CustomFields CF
		ON CFV.CustomFieldID = CF.CustomFieldID
	WHERE 
		CFV.EntityID = @MachineID
	AND	CF.GroupID = 26476
	AND CF.SubGroupID = 4476
) Discrimination
	ON ValueOfLoad.RN = Discrimination.RN

END
GO