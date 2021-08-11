SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create  FUNCTION [dbo].[fn_ModuleDepartment](@EntityID INT)
	RETURNS VARCHAR(8000)
AS 
BEGIN 

DECLARE @Value VARCHAR(255)
DECLARE @Line Cursor
DECLARE @Return VARCHAR(8000)


SET @Line = CURSOR FAST_FORWARD FOR
	SELECT L.Value FROM ModuleAssignees EG
	Left Join Staff S WITH(NOLOCK) on S.STaffID = EG.StaffID 
	LEFT JOIN Lookup L WITH(NOLOCK) ON L.LookupID = S.JobDepartment WHERE EG.ModuleID = @EntityID 

SET @Return = ''

OPEN @Line
FETCH NEXT FROM @Line INTO @Value

WHILE @@FETCH_STATUS = 0
BEGIN 
	Set @Return = @Return + @Value + ', '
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