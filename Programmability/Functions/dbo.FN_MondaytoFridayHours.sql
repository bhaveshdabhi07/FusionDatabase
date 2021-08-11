SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
/***************************************************************************
Created by		:	Hemanshu
Created date	:	06/14/2019
Last modified by:	Hemanshu
Last modified	:	06/14/2019 
*************************************************************************/
CREATE FUNCTION [dbo].[FN_MondaytoFridayHours](
	@StartDate Datetime,
	@EndDate Datetime
)
RETURNS Float
AS
BEGIN
	-- Declare the return variable here

    DECLARE @TOTALHOURS FLOAT
	SET @TOTALHOURS=
	
	(SELECT
	 (DATEDIFF(dd, @StartDate, @EndDate) + 1) -
	 (DATEDIFF(wk, @StartDate, @EndDate) * 2) -
     (CASE WHEN DATENAME(dw, @StartDate) = 'Sunday' THEN 1 ELSE 0 END) - 
     (CASE WHEN DATENAME(dw, @EndDate) = 'Saturday' THEN 1 ELSE 0 END))
	-- Return the result of the function

	RETURN @TOTALHOURS

END
GO