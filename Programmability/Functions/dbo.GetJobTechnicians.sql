SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetJobTechnicians](@JobID INT)
RETURNS VARCHAR(8000)
AS
BEGIN

DECLARE @Return VARCHAR(8000)
DECLARE @Division VARCHAR(255)
DECLARE @Line CURSOR

--SET @EntityContactID = 105736
SET @Return = ''

SET @Line = CURSOR FAST_FORWARD FOR SELECT
  ISNULL(S.Firstname, '') + ' ' + ISNULL(S.Surname, '') AS [Contact]
FROM Staff S
LEFT JOIN JobTechnician JT
  ON JT.StaffID = S.StaffID
WHERE JT.ProjectID = @JobID AND JT.IsTechnician='true'

OPEN @Line

FETCH NEXT FROM @Line INTO @Division

WHILE @@FETCH_STATUS = 0 BEGIN
SET @Return = @Return + @Division + ', '
FETCH NEXT FROM @Line INTO @Division
END

CLOSE @Line
DEALLOCATE @Line

IF @Return <> '' BEGIN
SET @Return = LTRIM(@Return)
SET @Return = RTRIM(@Return)
SET @Return = SUBSTRING(@Return, 0, LEN(@Return))
END

RETURN @Return
END

GO