SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_IMPORT_SIMS_STOCK]
@list UT_STOCK_IMPORT READONLY
AS
BEGIN
SET NOCOUNT OFF
INSERT INTO dbo.SIMS_STOCK  
(  
SERIAL_NUMBER,  
SimNo,  
SimKitBoxNo,  
SimKitBrickNo,  
NetworkProvider  
)  
SELECT l.SERIAL_NUMBER,l.SimNo,l.SimKitBoxNo,l.SimKitBrickNo,l.NetworkProvider FROM @list l 
LEFT join SIMS_STOCK ss on ISNULL(l.SimNo,0) = ISNULL(ss.SimNo,0) AND ISNULL(l.SimKitBoxNo,0) = ISNULL(ss.SimKitBoxNo,0) AND ISNULL(l.SimKitBrickNo,0) = ISNULL(ss.SimKitBrickNo,0)
WHERE ss.SIMSStockID is null
select ''
END
GO