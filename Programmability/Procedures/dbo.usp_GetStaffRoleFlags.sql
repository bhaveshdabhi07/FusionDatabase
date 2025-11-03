SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[usp_GetStaffRoleFlags]
    @UserID INT,
    @IsonlineLeaveApprove BIT OUTPUT,
    @IsHRReviewer BIT OUTPUT,
    @IsDetailApprover BIT OUTPUT
AS
BEGIN
	SELECT
	    TOP 1
		@IsonlineLeaveApprove = ISNULL(S.IsonlineLeaveApprove, 0),
		@IsHRReviewer = ISNULL(S.isHRReviewer, 0),
		@IsDetailApprover = ISNULL(S.isDetailApprover, 0)
	FROM Staff S
	INNER JOIN Users U ON S.StaffID = U.StaffID
	WHERE U.UserID = @UserID
	ORDER BY S.StaffID DESC;
END
GO