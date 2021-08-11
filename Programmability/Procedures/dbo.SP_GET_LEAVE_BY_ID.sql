SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GET_LEAVE_BY_ID](@LeaveID int,@IsAdmin bit,@UserID int,@IsonlineLeaveApprover bit)
AS
--Created by : MUBIN SAIYED
--Created date : 2019/05/18
--Modified by : MUBIN SAIYED
--Last modified : 2019/05/29
SELECT *,
Cast((Case when @IsAdmin = 0 and @IsonlineLeaveApprover=1 then 1
else 0 end) as bit) as isLeaveApprovable
from V_LEAVE_LIST WHERE LeaveID = @LeaveID and
(@IsAdmin =1 or ((UserID in 
(select usr.STaffID  from Users usr 
where usr.UserID IN (select UserID from OnlineLeaveApproval where ForUserID = @UserID)
or UserID = @UserID))))
GO