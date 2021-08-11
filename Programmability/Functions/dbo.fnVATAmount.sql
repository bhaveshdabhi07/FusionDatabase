SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[fnVATAmount](@Val Money) Returns Money
AS
BEGIN
	DECLARE  @VAT_PER Decimal(20,2), @RET MONEY
	Select @VAT_PER = OptVal From Options Where OptName='VAT_PER'
	SET @RET = @Val/100 * @VAT_PER
	RETUrN @RET
END
GO