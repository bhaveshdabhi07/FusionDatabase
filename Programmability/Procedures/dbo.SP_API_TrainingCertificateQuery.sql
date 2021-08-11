SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_API_TrainingCertificateQuery] 
(
@UserID bigint, @FilterLearnerCertificateID bigint, @FilterCertificateNumber varchar(4000),  @FilterLearnerID bigint, @FilterLearnerIDNumber varchar(255), @FilterLearnerFirstName varchar(255), @FilterLearnerSurname varchar(255)
)
AS

--Created by		:	Hal Fynn
--Created date		:	2018/10/02 14:24
--Last modified by	:	Hal Fynn
--Last modified		:	2019/03/20 08:10

SELECT 
LC.LearnerCertificateID as [TrainingCertificateID],
LC.LearnerID,
L.NationalID as [LearnerIDNumber],
L.Firstname as [LearnerFirstName],
L.Surname as [LearnerSurname],
LC.CertificateName as [CertificateName],
LC.CertificateNum  as [CertificateNumber],
convert(varchar,LC.IssueDate,111) as [DateIssued],
convert(varchar,LC.ExpiryDate,111) as [DateExpiring],
convert(varchar,isnull(LC.EndDate, CS.EndDate),111) as [DateCourseEnded]
FROM LearnerCertificates LC
LEFT JOIN (SELECT LearnerID, NationalID, FirstName, Surname FROM Learners ) L
	ON LC.LearnerID = L.LearnerID
LEFT JOIN (SELECT CourseScheduleEnrolementID, LearnerID, CourseScheduleID  FROM CourseScheduleEnrolement) CSE
	ON LC.CourseScheduleEnrolementID = CSE.CourseScheduleEnrolementID 
LEFT JOIN (SELECT CourseScheduleID , EndDate  FROM CourseSchedule ) CS
	ON CSE.CourseScheduleID = CS.CourseScheduleID 
WHERE 
	(LC.LearnerCertificateID = @FilterLearnerCertificateID OR isnull(@FilterLearnerCertificateID,0) = 0)
	AND
	(LC.CertificateNum like @FilterCertificateNumber OR isnull(@FilterCertificateNumber,'') = '')
	AND
	(LC.LearnerID = @FilterLearnerID OR isnull(@FilterLearnerID,0) = 0)
	AND
	(L.NationalID like @FilterLearnerIDNumber OR isnull(@FilterLearnerIDNumber,'') = '')
	AND
	(L.FirstName like @FilterLearnerFirstName OR isnull(@FilterLearnerFirstName,'') = '')
	AND
	(L.SurName like @FilterLearnerSurname OR isnull(@FilterLearnerSurname,'') = '')
	
ORDER BY LC.LearnerID, LC.CertificateNum
GO