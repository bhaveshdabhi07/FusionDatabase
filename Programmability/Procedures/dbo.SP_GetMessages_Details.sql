SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_GetMessages_Details]
(@StaffID int,@UserID int,@IsAdmin bit,
@IsTimesheet bit,@IsTimesheetApprover bit,@IsAuthMsg bit,
@IsLeave bit,@IsLeaveApprover bit,@IsClaim bit,@IsClaimApprover bit,
@IsDetail bit,@IsDetailApprover bit,@IsLead bit,@IsOpportunity bit,
@IsAction bit,@IsQuote bit,@IsNote bit,@DefaultDivisionID int,
@JobDepartment int,@IsNoteAdmin bit,@IsReview bit,
@IsDeal bit,@IsClient bit,@EntityID int,
@IsProject bit,@IsCRM bit,@IsPayroll bit,@IsTicket bit)
as


--Created by		 :      Freddy Schlechter
--Created date       :      2019/05/13 13:30
--Last modified by   :      Freddy Schlechter
--Last modified      :      2019/05/13 13:30



/*
--TEST Params
DECLARE @StaffID as int
DECLARE @UserID as int
DECLARE @IsAdmin as bit
DECLARE @IsTimesheet as bit
DECLARE @IsLeave as bit
DECLARE @IsClaim as bit
DECLARE @IsDetail as bit
DECLARE @IsDetailApprover as bit
DECLARE @IsLead as bit
DECLARE @IsDeal as bit
DECLARE @IsClient as bit 
DECLARE @IsOpportunity as bit
DECLARE @IsAction as bit 
DECLARE @IsQuote as bit
DECLARE @IsNote as bit
DECLARE @IsReview as bit
DECLARE @IsProject as bit
DECLARE @IsCRM as bit
DECLARE @IsTicket as bit
SET @StaffID = 1
SET @UserID = 1
SET @IsAdmin = 0
SET @IsTimesheet = 0
SET @IsLeave = 1 
SET @IsClaim = 0
SET @IsDetail = 0
SET @IsDetailApprover = 0
SET @IsLead = 0
SET @IsDeal = 0
SET @IsClient = 0
SET @IsOpportunity = 0
SET @IsAction = 0
SET @IsQuote =0
SET @IsNote = 0
SET @IsReview = 0
SET @IsProject = 0
SET @IsCRM = 0
SET @IsTicket = 0
*/



DECLARE @PageAccessDate AS DateTime
DECLARE @TimesheetOpenID  AS int
DECLARE @TimesheetPostedID AS int
DECLARE @TimesheetDeclinedID AS int
DECLARE @DetailDeclinedID as int
DECLARE @DetailPendingID AS int
DECLARE @Notifications AS TABLE
(
[Notification Type] varchar(max),
[Staff Member] varchar(max),
[Leave Type] varchar(max),
[Days Taken] varchar(max),
[Status] varchar(max)
)



/********************************************************************************************
LEAVE MESSAGES
********************************************************************************************/
IF @IsLeave = 1 
BEGIN
INSERT INTO @Notifications  ([Notification Type], [Staff Member],[Leave Type],[Days Taken],[Status])
SELECT 
	'IsLeave',
	S.Firstname + ' ' + S.Surname AS [Staff Member],
	LT.LeaveType AS [Leave Type],
	L.NoDaysTaken AS [Days Taken],
	'Pending' AS [Status]
FROM Leave L
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON L.UserID = U.StaffID
Left Join Staff S
ON S.StaffID = U.StaffID
Left Join LeaveType LT
ON LT.LeaveTypeID = L.LeaveTypeID
WHERE 
isnull(L.IsRejected,0) = 0 
AND isnull(L.IsGranted,0) = 0
AND 
(
(L.Appr1 = @StaffID AND isnull(L.IsAppr1,0) = 0)
OR
(L.Appr2 = @StaffID AND isnull(L.IsAppr1,0) = 1 AND isnull(L.IsAppr2,0) = 0 )
OR
(L.Appr3 = @StaffID AND isnull(L.IsAppr1,0) = 1 AND isnull(L.IsAppr2,0) = 1 AND isnull(L.IsAppr3,0) = 0)
)
END


SELECT * FROM @Notifications 
--WHERE Isnull(Listcount,0) > 0
GO