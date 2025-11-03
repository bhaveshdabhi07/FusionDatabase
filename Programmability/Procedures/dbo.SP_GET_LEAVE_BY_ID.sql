SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LEAVE_BY_ID](@LeaveID int,@IsAdmin bit,@UserID int,@IsonlineLeaveApprover bit)
AS
--Created by : MUBIN SAIYED
--Created date : 2019/05/18
--Modified by : MUBIN SAIYED
--Last modified : 2019/05/29

DECLARE @IsonlineLeaveApprove AS bit = 0;
DECLARE @IsHRReviewer AS bit = 0;
DECLARE @IsDetailApprover AS bit = 0;
SELECT
    @IsonlineLeaveApprove = ISNULL(S.IsonlineLeaveApprove, 0),
    @IsHRReviewer = ISNULL(S.isHRReviewer, 0),
    @IsDetailApprover = ISNULL(S.isDetailApprover, 0)
FROM Staff S
INNER JOIN Users U ON S.StaffID = U.StaffID
WHERE U.UserID = @UserID;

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