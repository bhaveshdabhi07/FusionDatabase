SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GetMessages_Details_MiPay] (@StaffID int)
AS

--Created By	: Freddy Schlechter
--Created Date	: 2020-05-20


--DECLARE @STAFFID as int = 1
SELECT 
CAST(AP.DatePaid as date) as [Date],
S.FirstName + ' ' + S.Surname as [StaffMember],
S.StaffPicture
FROM AccPayroll AP
Left Join Staff S
ON AP.StaffID = S.StaffID
WHERE AP.StaffID = @StaffID
              AND DATEDIFF(DAY,AP.DatePaid, GETDATE()) > 0
              AND DATEDIFF(DAY,AP.DatePaid, GETDATE()) < 20
              AND DAY(GETDATE()) < 10
GO