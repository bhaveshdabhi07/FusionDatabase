SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetActiveForms](@UserID AS INT)
RETURNS VARCHAR(MAX) AS
BEGIN

DECLARE @HiddenParentForms TABLE (
[Value] INT
)

DECLARE @HiddenChildForms TABLE (
[Value] INT
)

DECLARE @str INT
DECLARE @index INT
DECLARE @input VARCHAR(MAX)

SET @input = (SELECT TOP 1 HiddenParentIDs FROM Users WHERE UserID = @UserID)

IF(@input is not null)

      BEGIN

            SET @index = CharIndex(',',@input)

            WHILE @index > 0

            BEGIN

                  SET @str = SUBSTRING(@input,1,@index-1)

                  SET @input = SUBSTRING(@input,@index+1,LEN(@input)-@index)

                  INSERT INTO @HiddenParentForms values (@str)

                  SET @index = CharIndex(',',@input)

            END

            SET @str = @input

            INSERT INTO @HiddenParentForms values (@str)

      END

SET @input = (SELECT TOP 1 HiddenWindowIDs FROM Users WHERE UserID = @UserID)

IF(@input is not null)

      BEGIN

            SET @index = CharIndex(',',@input)

            WHILE @index > 0

            BEGIN

                  SET @str = SUBSTRING(@input,1,@index-1)

                  SET @input = SUBSTRING(@input,@index+1,LEN(@input)-@index)

                  INSERT INTO @HiddenChildForms values (ISNULL(@str,0))

                  SET @index = CharIndex(',',@input)

            END

            SET @str = @input

            INSERT INTO @HiddenChildForms values (@str)

      END

DECLARE @Table TABLE (
TaskID INT,
ItemName VARCHAR(500),
Processed BIT
)

DECLARE @ID INT
DECLARE @Forms VARCHAR(MAX)

DECLARE @iLen int, @i int, @sPAD varchar(50)
SELECT
@iLen = MAX(LEN(DisplayName))
FROM glpTask
WHERE (TaskIDParent IS NULL)
AND ISNULL(Hidden, 0) = 0
AND TaskID NOT IN (SELECT ISNULL([Value],0) FROM @HiddenParentForms)

SET @i = 0

SET @sPAD = ''

While (@i<@iLen)
BEGIN
SET @sPAD = @sPAD + ' '
SET @i = @i + 1
END

INSERT INTO @Table
SELECT
ch.TaskID
   ,LEFT(par.DisplayName, @iLen) + ' -> ' + ch.DisplayName AS [ItemName]
   ,0
FROM glpTask par
JOIN glpTask ch
ON par.TaskID = ch.TaskIDParent
WHERE ISNULL(ch.Hidden, 0) = 0
AND ISNULL(par.Hidden, 0) = 0
AND ch.TaskID NOT IN (SELECT ISNULL([Value],0) FROM @HiddenChildForms)
ORDER BY par.displayname, par.Rank, ch.Rank

WHILE (SELECT
COUNT(*)
FROM @Table
WHERE Processed = 0)
> 0
BEGIN

SELECT TOP 1
@ID = TaskID
FROM @Table
WHERE Processed = 0

SET @Forms = ISNULL(@Forms,'') + (SELECT TOP 1
ISNULL(ItemName,'')
FROM @Table
WHERE Processed = 0)
+ ' | '

UPDATE @Table
SET Processed = 1
WHERE TaskID = @ID
END

RETURN @Forms

END
GO