SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnFormatNumber](@NoToConvert  as DECIMAL(38, 8))
RETURNS VARCHAR(50) AS
BEGIN
DECLARE @FormattedNumber VARCHAR(50)
DECLARE @NoOfDecimals AS integer
DECLARE @Sign as varchar(1)

SET @Sign = (SELECT CASE WHEN @NoToConvert < 0 then '-' Else '' END)
SET @NoToConvert = Abs(@NoToConvert)
SET @NoOfDecimals = (SELECT isnull((SELECT Top 1 isnull(CustValue,2) FROM CRMSetup where [Description] = 'GenAccSettings' AND Variable = 'NoOfDecimals'),2))
SET @NoToConvert = (SELECT round(round(round(round(@NoToConvert,@NoOfDecimals +3),@NoOfDecimals +2), @NoOfDecimals+1),@NoOfDecimals))

SET @FormattedNumber =  left(Convert(varchar,Cast(round(@NoToConvert,@NoOfDecimals) as money),1), charindex('.',Convert(varchar,Cast(round(@NoToConvert,@NoOfDecimals ) as money),1)))
+
LEFT(
CASE
WHEN round(@NoToConvert - floor(@NoToConvert),@NoOfDecimals) >= 1
THEN '0000000000'
ELSE
LEFT('0000000000',  9  - LEN(Convert(varchar,cast(round(@NoToConvert - floor(@NoToConvert),@NoOfDecimals) * 1000000000 as bigint))))
+
Convert(varchar,cast(round(@NoToConvert - floor(@NoToConvert),@NoOfDecimals)  * 1000000000 as bigint))
END
, @NoOfDecimals)

--DYLAN 20171004 to remove the '.' when there are no decimanls
SET @FormattedNumber = CASE WHEN (@NoOfDecimals = 0) AND RIGHT(@FormattedNumber,1) = '.' THEN LEFT(@FormattedNumber,LEN(@FormattedNumber)-1) ELSE @FormattedNumber END

RETURN @Sign + @FormattedNumber

END
GO