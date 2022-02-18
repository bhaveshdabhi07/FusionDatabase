SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Notes]
(@StaffID int,
@UserID int
)
as

--DECLARE @StaffID int = 1
--DECLARE @UserID int = 1

--Created by			:      Freddy Schlechter
--Created date          :      2022/02/17 21:30
--Last modified by		:     
--Last modified         :      
SELECT 
	NB.NoticeID,
	L.Value as [NoticeType],
	NB.Summary as Summary,
	NB.Details as [Details],
	NB.Hyperlink
FROM NoticeBoard NB
LEFT JOIN (SELECT * FROM BusinessUnitNote WHERE JobDepartmentID IN (SELECT JobDepartment FROM Staff WHERE StaffID = @StaffID )) BUN
ON NB.NoticeID = BUN.NoticeID AND NB.MessageType = 'Business Unit'
LEFT JOIN (SELECT * FROM ReadNote WHERE UserID = @UserID ) RN 
ON NB.NoticeID = RN.NoticeID 
LEFT JOIN (SELECT * FROM NoticeStaff WHERE StaffID = @StaffID )  NS
ON NB.NoticeID = NS.NoticeID AND NB.MessageType = 'Staff'
LEFT JOIN (SELECT * FROM NoticeDivision WHERE DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID )) DN
ON NB.NoticeID = DN.NoteID AND NB.MessageType = 'Division'
Left Join Lookup L
ON NB.NoticeType = L.LookupID
WHERE RN.UserID is null
AND    (
(NB.MessageType = 'Business Unit' AND BUN.JobDepartmentID is not null)
OR
(NB.MessageType = 'Staff' AND NS.StaffID is not null)
)
GO