SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE  FUNCTION [dbo].[GetStaffDescription](@ProjectID INT)
	RETURNS VARCHAR(Max)
AS
BEGIN
	DECLARE @Return VARCHAR(Max)
	DECLARE @Division VARCHAR(max)
	DECLARE @Line CURSOR

SET @Return = ''

SET @Line = CURSOR FAST_FORWARD FOR SELECT
  ISNULL(S.Jobdiscr,'')as [Job Descr]
FROM Staff S
LEFT JOIN ProjectManagers PM
  ON PM.StaffID = S.StaffID
WHERE PM.ProjectID = @ProjectID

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