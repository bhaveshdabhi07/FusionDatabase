SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Skills_Import] (@certification VARCHAR(500), @description VARCHAR(1000), @StartDate DATETIME, @EndDate DATETIME, @staffemail VARCHAR(100))
AS

------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
--
-- Created By   : Dylan Auton
-- Date Created : 2020/09/22
-- Modified By  : Dylan Auton
-- Modified Date: 2021/10/29
--
------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------

--DECLARE @certification VARCHAR(500) = 'Design'  
--DECLARE @description VARCHAR(1000) = 'Design extends the hero''s understanding of Object-Oriented programming and introduces design concepts such as design patterns. Additional design concepts are incorporated to provide a well-rounded understanding of the importance of design, such as service design and a high-level overview of architectural principles.' 
--DECLARE @StartDate DATETIME = '2021-10-01 00:00:00.453'
--DECLARE @EndDate DATETIME = '2021-10-29 12:30:44.453'
--DECLARE @staffemail VARCHAR(100) = 'zenandeg@bbd.co.za'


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


INSERT INTO UserSkill(StaffID,CreatedDate,FromDate,ToDate,InstitutionID,SkillTypeID,Description)
	SELECT
	S.StaffID,
	GETDATE(),
	@StartDate,
	@EndDate,
	Linst.LookupID,
	Lcert.LookupID,
	@description
FROM Users U
LEFT Join Staff S
	ON S.StaffID = U.StaffID
LEFT JOIN Lookup Linst
	On Linst.class = 'SkillInstitution'
	AND Linst.Value = 'BBD'
LEFT JOIN Lookup Lcert
	On Lcert.class = 'Certification'
	AND Lcert.Value = @certification
LEFT JOIN UserSkill US
	ON US.StaffID = S.StaffID
	AND US.InstitutionID = Linst.LookupID
	AND US.SkillTypeID = Lcert.LookupID
	AND US.Description  = @description
	AND US.FromDate = @StartDate
	AND US.ToDate = @EndDate
WHERE S.BusinessEmail = @staffemail
	AND U.UserID IS NOT NULL
	AND US.ID IS NULL
GO