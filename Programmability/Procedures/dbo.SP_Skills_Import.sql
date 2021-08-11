SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Skills_Import] (@certification VARCHAR(500), @description VARCHAR(1000), @year INT, @staffemail VARCHAR(100))
AS

------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
--
-- Created By   : Dylan Auton
-- Date Created : 2020/09/22
-- Modified By  : Dylan Auton
-- Modified Date: 2020/10/08
--
------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------

Insert Into Lookup (Class,Value,IsOnlineLookup)
Select 
'SkillYear',
@year,
1
Where 
	(SELECT TOP 1 LookupID FROm lookup  WHERE Value = @year AND Class = 'SkillYear') IS NULL
	AND ISNULL(@year,'') <> ''

Insert Into Lookup (Class,Value,IsOnlineLookup)
Select 
'SkillInstitution',
'BBD',
1
Where 
	(SELECT TOP 1 LookupID FROm lookup  WHERE Value = 'BBD' AND Class = 'SkillInstitution') IS NULL


Insert Into Lookup (Class,Value,IsOnlineLookup)
Select 
'CertificationType',
'Internal Training',
1
Where 
	(SELECT TOP 1 LookupID FROm lookup  WHERE Value = 'Internal Training' AND Class = 'CertificationType') IS NULL

Insert Into Lookup (Class,Value,IsOnlineLookup,TempID)
Select Distinct
'Certification',
@certification,
1,
KT.LookupID
FROM (SElect * From Lookup where Class = 'CertificationType' AND Value = 'Internal Training') KT
Where 
	(SELECT TOP 1 LookupID FROm lookup  WHERE Value = @certification AND Class = 'Certification') IS NULL
	AND ISNULL(@certification,'') <> ''


INSERT INTO UserSkill(UserID,CreatedDate,YearID,InstitutionID,SkillTypeID,Description)
SELECT 
	S.StaffID,
	GETDATE(),
	Lyear.LookupID,
	Linst.LookupID,
	Lcert.LookupID,
	@description

FROM Users U
LEFT Join Staff S
	ON S.StaffID = U.StaffID
LEFT JOIN Lookup Lyear 
	On Lyear.class = 'SkillYear'
		AND Lyear.Value = @year
LEFT JOIN Lookup Linst 
	On Linst.class = 'SkillInstitution'
		AND Linst.Value = 'BBD'
LEFT JOIN Lookup Lcert 
	On Lcert.class = 'Certification'
		AND Lcert.Value = @certification
LEFT JOIN UserSkill US
	ON US.UserID = S.StaffID
		AND US.YearID = Lyear.LookupID
		AND US.InstitutionID = Linst.LookupID
		AND US.SkillTypeID = Lcert.LookupID
		AND US.Description  = @description
WHERE S.BusinessEmail = @staffemail
		AND U.UserID IS NOT NULL
		AND US.ID IS NULL
GO