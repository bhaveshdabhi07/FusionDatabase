SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Stock_SN_Availability] 
(
@StockID  bigint,
@ContainerID  bigint,
@SerialNumber  varchar(500)
)

AS
--Created by	:	Hal Fynn
--Created date	:	2017/11/10 11:27
--Last modified	:	2017/11/10 11:27

/*
DECLARE @StockID As bigint
DECLARE @ContainerID as bigint
DECLARE @SerialNumber as varchar(500)
SET @StockID = 9
SET @ContainerID= 1
SET @SerialNumber = '888999'
*/


DECLARE @Error  as varchar(8000)

--Check for stock still requiring serial numbers
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT top 1 'The following item still requires a serial number to be captured: ' + isnull(STK.StockDescription ,'')
FROM AccStock STK
WHERE isnull(Stk.RequiresScanning,0) = 1
AND STK.StockID = @StockID 
AND ISNULL(@SerialNumber,'') = ''),'')

--Check that stock of specified serial number is available
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT top 1 'The following serial number is not available: '  + isnull(STK.StockDescription ,'') + ' - ' + @SerialNumber 
FROM AccStock STK
LEFT JOIN (SELECT StockID,SUM(isnull(Qty * Ratio ,0)) as [Qty] FROM AccStockControl WHERE ContainerID = @ContainerID AND StockID = @StockID AND ltrim(rtrim(SerialNumber)) like ltrim(rtrim( @SerialNumber )) GROUP BY StockID ) SC
ON SC.StockID = STK.StockID
WHERE 
isnull(Stk.RequiresScanning,0) = 1
AND isnull(SC.Qty,0) < 1
AND STK.StockID = @StockID 
),'')


IF replace(isnull(@Error,''),char(13),'') <> '' 
BEGIN
	--If there were validation errors, then return them as text
	SELECT @Error as [Error]
END
ELSE
   SELECT ''

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO