SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Record_LogIn](@USerID INT, @LoginSystem VARCHAR(50))
AS


--Created by    : Dylan Auton
--Created date  : 2019/01/07 11:15
--Modified by : Dylan Auton
--Last modified : 2019/01/29 11:15

/*
DECLARE @USerID as INT
DECLARE @LoginSystem as VARCHAR(50)

SET @USerID = 1
SET @LoginSystem = 'JobsApp'
*/

INSERT INTO Loggin_report(UserID, Date,LoginSystem)
SELECT
@UserID,
GETDATE(),
@LoginSystem
WHERE ISNULL(@UserID,0) <> 0 AND ISNULL(@LoginSystem,'') <> ''
GO