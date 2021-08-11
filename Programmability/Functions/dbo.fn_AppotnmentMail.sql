SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_AppotnmentMail](@EntityID INT)
	RETURNS VARCHAR(8000)
AS 
BEGIN 

DECLARE @Value VARCHAR(255)
DECLARE @Line Cursor
DECLARE @Return VARCHAR(8000)


SET @Line = CURSOR FAST_FORWARD FOR

select 
Email
from
(
SELECT
 attendeeid,'Email Invite' as Staff ,Email as Email,'N/A' as Accepted
FROM Attendees Att
--LEFT JOIN Users U ON u.userid = att.userid
 WHERE isnull(Email,'')<>''and att.appid = @EntityID
--ORDER BY u.username
Union all
SELECT
 attendeeid,isnull(U.FirstName,'')+ ' ' + isnull(U.Surname,'') as Staff,isnull(S.Email,'') as Email, CASE Accepted WHEN 1 THEN 'Accepted' WHEN 0 THEN 'Declined' ELSE 'Waiting' END as Accepted
FROM Attendees Att
LEFT JOIN Users U ON u.userid = att.userid
Left Join Staff S on S.StaffID=U.StaffID
 WHERE isnull(U.FirstName,'')+ ' ' + isnull(U.Surname,'') <>'' and att.appid = @EntityID
--ORDER BY u.username
)A

SET @Return = ''

OPEN @Line
FETCH NEXT FROM @Line INTO @Value

WHILE @@FETCH_STATUS = 0
BEGIN 
	Set @Return = @Return + @Value + ';'
	FETCH NEXT FROM @Line INTO @Value
END
CLOSE @Line
DEALLOCATE @Line

IF @Return <> ''
BEGIN
	SET @Return =  LEFT(@Return, Len(@Return) - 1)
END
ELSE
BEGIN
	SET @Return = ''
END 

RETURN @Return

END
GO