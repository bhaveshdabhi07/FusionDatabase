SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetResourcesLinkedToProjectsOfStaff] (@StaffID INT)
RETURNS VARCHAR(4000)
AS
BEGIN

DECLARE @Return VARCHAR(8000)
DECLARE @Division VARCHAR(255)
DECLARE @Line CURSOR

SET @Return = ''

SET @Line = CURSOR FAST_FORWARD FOR SELECT DISTINCT
  ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS [Staff Name]
FROM ModuleAssignees MA
LEFT JOIN Staff S ON S.StaffID = MA.StaffID
LEFT JOIN Modules M ON M.ModuleID = MA.ModuleID
WHERE MA.StaffID IN (SELECT StaffID FROM ModuleAssignees WHERE ModuleID IN (SELECT ModuleID FROM ModuleAssignees WHERE StaffID = @StaffID)) AND MA.StaffID <> @StaffID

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