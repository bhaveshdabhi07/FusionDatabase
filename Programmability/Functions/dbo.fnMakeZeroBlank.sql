SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnMakeZeroBlank]  (@paramValue Varchar(100))
RETURNS Varchar(100)
AS
BEGIN
  DECLARE @retValue Varchar(100)
  Select @retValue = CASE
		WHEN @paramValue IN ('0','0.00','0.00%') THEN  ''
		ELSE @paramValue 
  END
  Return @retValue 
END
GO