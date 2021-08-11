SET QUOTED_IDENTIFIER OFF

SET ANSI_NULLS ON
GO



CREATE FUNCTION [dbo].[jobentitylist](@ProjectID AS INT) RETURNS VARCHAR(8000)
AS
BEGIN
DECLARE @Value VARCHAR(255)
DECLARE @Name VARCHAR(255)
DECLARE @Surname VARCHAR(255)
DECLARE @PrjLine Cursor
DECLARE @Return VARCHAR(8000)


SET @PrjLine = CURSOR FAST_FORWARD FOR
      SELECT P.ProjectID, ISNULL(EC.FirstName,''), ISNULL(EC.Surname,'') FROM ProjContacts P WITH(NOLOCK) 
      LEFT JOIN EntityContact EC WITH(NOLOCK) ON EC.EntityContactID = P.EntityContactID WHERE P.ProjectID = @ProjectID

SET @Return = ''

OPEN @PrjLine
FETCH NEXT FROM @PrjLine INTO @Value,@Name,@Surname

WHILE @@FETCH_STATUS = 0
BEGIN 
      Set @Return = @Return + @Name + ' ' + @Surname + ', '
      FETCH NEXT FROM @PrjLine INTO @Value,@Name,@Surname
END

IF @Return <> ''
BEGIN
      SET @Return =  LEFT(@Return, Len(@Return) - 1)
END
CLOSE @PrjLine
DEALLOCATE @PrjLine

RETURN @Return
END
GO