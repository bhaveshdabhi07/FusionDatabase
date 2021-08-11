SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[GetEntityGroup](@EntityID INT)
	RETURNS VARCHAR(8000)
AS
BEGIN

	DECLARE @Return VARCHAR(8000)
	DECLARE @Group VARCHAR(255)
	DECLARE @Line CURSOR

SET @Return = ''

SET @Line = CURSOR FAST_FORWARD FOR SELECT
  ISNULL(L.Value,'')
FROM EntityGroup EG
LEFT JOIN Lookup L
	ON L.Class LIKE 'group' AND
		L.LookupID = EG.GroupID
WHERE EG.EntityID = @EntityID

OPEN @Line

FETCH NEXT FROM @Line INTO @Group

WHILE @@FETCH_STATUS = 0 BEGIN
SET @Return = @Return + @Group + ', '
FETCH NEXT FROM @Line INTO @Group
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