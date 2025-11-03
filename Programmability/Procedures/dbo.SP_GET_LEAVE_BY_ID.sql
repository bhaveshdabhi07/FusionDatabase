SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LEAVE_BY_ID](@LeaveID int,@IsAdmin bit,@UserID int,@IsonlineLeaveApprover bit)
AS
--Created by : MUBIN SAIYED
--Created date : 2019/05/18
--Modified by : MUBIN SAIYED
--Last modified : 2019/05/29

DECLARE @IsonlineLeaveApprove AS bit = (select top 1 
										Cast(isnull(IsonlineLeaveApprove,0) as bit) 
										from Staff 
										where StaffID=
										(select top 1 StaffID 
										from Users where UserID=@UserID))

DECLARE @IsHRReviewer AS bit = (select top 1 
										Cast(isnull(isHRReviewer,0) as bit) 
										from Staff 
										where StaffID=
										(select top 1 StaffID 
										from Users where UserID=@UserID))

DECLARE @IsDetailApprover AS bit = (select top 1 
										Cast(isnull(isDetailApprover,0) as bit) 
										from Staff 
										where StaffID=
										(select top 1 StaffID 
										from Users where UserID=@UserID))

SELECT *,
Cast((Case when @IsAdmin = 0 and @IsonlineLeaveApprover=1 then 1
else 0 end) as bit) as isLeaveApprovable
from V_LEAVE_LIST WHERE LeaveID = @LeaveID and
(@IsAdmin =1 or ((UserID in 
(select usr.STaffID  from Users usr 
where usr.UserID IN (select UserID from OnlineLeaveApproval where ForUserID = @UserID)
or UserID = @UserID))
or (@IsonlineLeaveApprove=1 and @IsHRReviewer=1 and @IsDetailApprover=1 
	and (UserID in  
	(SELECT DISTINCT u.StaffID
	FROM UserDivisions ud
	INNER JOIN Users u ON ud.UserID = u.UserID
	WHERE ud.DivisionID IN (
		SELECT DivisionID
		FROM UserDivisions
		WHERE UserID = @UserID
		  AND DivisionID IS NOT NULL
	)
	AND ud.DivisionID IS NOT NULL))
)
))
GO