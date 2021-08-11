SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create  FUNCTION [dbo].[GetMachineSerialNo](@MachineConfigID INT)
	RETURNS VARCHAR(8000)
AS
BEGIN

	DECLARE @Return VARCHAR(8000)
	DECLARE @Division VARCHAR(255)
	DECLARE @Line CURSOR

SET @Return = ''

SET @Line = CURSOR FAST_FORWARD FOR SELECT
  EC.Serialno AS [SerialNo]
FROM MachineDetails EC
WHERE EC.MachineConfigID = @MachineConfigID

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