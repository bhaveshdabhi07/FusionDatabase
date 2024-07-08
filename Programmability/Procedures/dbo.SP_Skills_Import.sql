SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Skills_Import] 
(
	@certification nvarchar(128),
	@description nvarchar(1024),
	@StartDate datetime, 
	@EndDate datetime, 
	@staffemail varchar(250)
)
AS

------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
--
--	Created By		: Dylan Auton
--	Date Created	: 2020/09/22
--	Modified By		: Werner Feyerabend
--	Modified Date	: 2024/07/02
--	Changes Made	: Preventing duplicates from inserting into UserSkill table
--
------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------

-- Testing variables:
/*
DECLARE 
	@certification nvarchar(128) = 'Design', 
	@description varchar(1024) = 'Design extends the hero''s understanding of Object-Oriented programming and introduces design concepts such as design patterns. Additional design concepts are incorporated to provide a well-rounded understanding of the importance of design, such as service design and a high-level overview of architectural principles.',
	@StartDate datetime = '2021-10-01 00:00:00.453',
	@EndDate datetime = '2021-10-29 12:30:44.453',
	@staffemail varchar(250) = 'zenandeg@bbd.co.za'
*/

BEGIN

	-- Insert lookups if they don't exist
	
	INSERT INTO [Lookup] 
	(
		Class, [Value], IsOnlineLookup
	)
	SELECT
		'SkillInstitution',
		'BBD',
		1
	WHERE NOT EXISTS
	(
		SELECT 1 
		FROM [Lookup]  
		WHERE [Value] = 'BBD' 
		AND Class = 'SkillInstitution'
	)
	
	INSERT INTO [Lookup] 
	(
		Class, [Value], IsOnlineLookup
	)
	SELECT
		'CertificationType',
		'Internal Training',
		1
	WHERE NOT EXISTS
	(
		SELECT 
			1
		FROM [Lookup]
		WHERE [Value] = 'Internal Training' 
		AND Class = 'CertificationType'
	)
	
	INSERT INTO [Lookup] 
	(
		Class, [Value], IsOnlineLookup, TempID
	)
	SELECT DISTINCT
		'Certification',
		@certification,
		1,
		KT.LookupID
	FROM 
	(
		SELECT 
			LookupID, 
			[Value] 
		FROM [Lookup] 
		WHERE Class = 'CertificationType' 
		AND [Value] = 'Internal Training'
	) KT
	WHERE NOT EXISTS
	(
		SELECT 1
		FROM [Lookup] 
		WHERE [Value] = @certification 
		AND Class = 'Certification'
	)
	AND ISNULL(@certification, '') <> ''
	
	
	-- Insert Userskill record
	
	INSERT INTO UserSkill
	(
		StaffID, CreatedDate, FromDate, ToDate, InstitutionID, SkillTypeID, [Description]
	)
	SELECT
		S.StaffID,
		GETDATE(),
		@StartDate,
		@EndDate,
		Linst.LookupID,
		Lcert.LookupID,
		@description
	FROM (SELECT StaffID, BusinessEmail FROM Staff) S
	LEFT JOIN (SELECT LookupID, Class, [Value] FROM [Lookup] WHERE Class = 'SkillInstitution') LINST
		ON LINST.[Value] = 'BBD'
	LEFT JOIN (SELECT LookupID, Class, [Value] FROM [Lookup] WHERE Class = 'Certification') LCERT
		ON LCERT.[Value] = @certification
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON S.StaffID = U.StaffID
	LEFT JOIN UserSkill US
		ON S.StaffID = US.StaffID
		AND LINST.LookupID = US.InstitutionID 
		AND LCERT.LookupID = US.SkillTypeID 
		AND @description = US.[Description]
		AND @StartDate = US.FromDate 
		AND @EndDate = US.ToDate
	WHERE S.BusinessEmail = @staffemail
	AND U.UserID IS NOT NULL
	AND US.ID IS NULL
END
GO