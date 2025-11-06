SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LEAVE_BY_ID](
@LeaveID int,
@IsAdmin bit,
@UserID int,
@IsonlineLeaveApprover bit=0,
@IsHRReviewer bit=0,
@IsDetailApprover bit=0
)
AS
--Created by : MUBIN SAIYED
--Created date : 2019/05/18
--Modified by : MUBIN SAIYED
--Last modified : 2019/05/29

SELECT DISTINCT
    VL.*,
    CAST(
        (CASE 
            WHEN @IsAdmin = 0 AND @IsonlineLeaveApprover = 1 THEN 1
            ELSE 0 
        END) AS bit
    ) AS isLeaveApprovable
FROM V_LEAVE_LIST VL
LEFT JOIN Users U1 
    ON VL.UserID = U1.StaffID
LEFT JOIN OnlineLeaveApproval OLA 
    ON OLA.ForUserID = @UserID 
    AND U1.UserID = OLA.UserID
LEFT JOIN Users U2 
    ON U2.UserID = @UserID
LEFT JOIN UserDivisions UD1 
    ON UD1.UserID = @UserID
LEFT JOIN UserDivisions UD2 
    ON UD2.DivisionID = UD1.DivisionID 
    AND UD2.DivisionID IS NOT NULL
LEFT JOIN Users U3 
    ON U3.UserID = UD2.UserID
WHERE VL.LeaveID = @LeaveID
AND (
      @IsAdmin = 1
      OR (
          VL.UserID IN (U1.StaffID)
          OR U1.UserID = @UserID
      )
      OR (
          @IsonlineLeaveApprover = 1 
          AND @IsHRReviewer = 1 
          AND @IsDetailApprover = 1
          AND VL.UserID IN (U3.StaffID)
      )
);
GO