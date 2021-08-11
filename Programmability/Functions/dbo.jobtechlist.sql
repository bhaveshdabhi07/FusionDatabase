SET QUOTED_IDENTIFIER OFF

SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[jobtechlist](@ProjectID AS INT) RETURNS VARCHAR(8000)
AS
BEGIN
DECLARE @Value VARCHAR(255)
DECLARE @Name VARCHAR(255)
DECLARE @Surname VARCHAR(255)
DECLARE @TechLine Cursor
DECLARE @Return VARCHAR(8000)


SET @TechLine = CURSOR FAST_FORWARD FOR
      SELECT JT.ProjectID, ISNULL(S.FirstName,''), ISNULL(S.Surname, '') FROM JobTechnician JT WITH(NOLOCK) 
      LEFT JOIN Staff S WITH(NOLOCK) ON S.StaffID = JT.StaffID WHERE JT.ProjectID = @ProjectID

SET @Return = ''

OPEN @TechLine
FETCH NEXT FROM @TechLine INTO @Value, @Name,@Surname

WHILE @@FETCH_STATUS = 0
BEGIN 
      Set @Return = @Return + @Name + ' ' + @Surname + ', '
      FETCH NEXT FROM @TechLine INTO @Value,@Name,@Surname
END

IF @Return <> ''
BEGIN
      SET @Return =  LEFT(@Return, Len(@Return) - 1)
END

CLOSE @TechLine
DEALLOCATE @TechLine

RETURN @Return
END
GO