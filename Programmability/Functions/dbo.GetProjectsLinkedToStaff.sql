SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetProjectsLinkedToStaff] (@StaffID INT)
RETURNS VARCHAR(4000)
AS
BEGIN

DECLARE @Return VARCHAR(8000)
DECLARE @Division VARCHAR(255)
DECLARE @Line CURSOR

SET @Return = ''

SET @Line = CURSOR FAST_FORWARD FOR SELECT DISTINCT
  CASE WHEN ISNULL(P.ProjectNum,'') = '' THEN
    ISNULL(P.ProjectName,'')
  WHEN ISNULL(P.ProjectName,'') = '' THEN
    ISNULL(P.ProjectNum,'')
  ELSE
    ISNULL(P.ProjectNum,'') + ' - ' + ISNULL(P.ProjectName,'') END AS [Projects]
FROM ModuleAssignees MA
LEFT JOIN Staff S ON S.StaffID = MA.StaffID
LEFT JOIN Modules M ON M.ModuleID = MA.ModuleID
LEFT JOIN Projects P ON P.ProjectID = M.ProjectID
WHERE MA.StaffID = @StaffID

OPEN @Line

FETCH NEXT FROM @Line INTO @Division

WHILE @@FETCH_STATUS = 0 BEGIN
IF @Division <> '' BEGIN
SET @Return = @Return + @Division + CHAR(10)
END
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