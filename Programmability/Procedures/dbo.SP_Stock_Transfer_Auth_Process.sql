SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Stock_Transfer_Auth_Process]
(@DocID bigint,
@UserID int,
@IsApproved bit,
@IsReject bit)
AS

---------------------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	21/08/2020
--Modified By	:	
--Modified Date	:	
--Comments		:	
------------------------------------

IF (@IsApproved = 1 AND @IsReject = 0)
BEGIN
Update EXPENDITURE_MASTER
Set isAccepted = 1,
isRejected = 0,
AcceptedBy = @UserID,
AcceptDate = GetDate()
Where DocID = @DocID
END

IF (@IsApproved = 0 AND @IsReject = 1)
BEGIN
Update EXPENDITURE_MASTER
Set isRejected = 1,
isAccepted = 0,
AcceptedBy = @UserID,
AcceptDate = GetDate(),
DocStatus = 'Rejected'
Where DocID = @DocID
END
GO