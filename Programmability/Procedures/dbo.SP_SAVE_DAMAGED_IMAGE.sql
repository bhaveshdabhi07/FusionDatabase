SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_SAVE_DAMAGED_IMAGE]
@ID as INT,
@StockImage as NVARCHAR(MAX)
AS
BEGIN
	update Hume_ExpiredDamaged
	set StockImage = @StockImage
	where ExpiredDamageID = @ID
END
GO