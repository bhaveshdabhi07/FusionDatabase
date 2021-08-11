SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SIMS_DealerStockReport]
	@Dealer AS Int = null,
	@Provider AS varchar(max) = null,
	@Year AS Int = null,
	@Month AS Int = null
AS
BEGIN
-- =============================================
-- Created By:		Bhavesh Dabhi
-- Create date: 2019-03-22
-- =============================================
SET NOCOUNT ON;


	SELECT 
	COUNT(*) as TotalStock
	FROM SIMS_STOCK s
	WHERE 
	(@Dealer IS NULL OR s.EntityID = @Dealer) AND
	(@Provider IS NULL OR s.NetworkProvider like '%' + @Provider + '%' ) AND
	(@Year IS NULL OR Year(s.[Date]) = @Year) AND
	(@Month IS NULL OR Month(s.[Date]) = @Month)

	SELECT 
	COUNT(*) as TotalStock
	FROM SIMS_STOCK s
	LEFT join SIMS_Activations sa on ISNULL(sa.SIM,0) = ISNULL(s.SimNo,0) AND ISNULL(sa.BOX_SERIAL_NUMBER,0) = ISNULL(s.SimKitBoxNo,0) AND ISNULL(sa.BRICK_SERIAL_NUMBER,0) = ISNULL(s.SimKitBrickNo,0)
	WHERE sa.SIMS_ActivationsID is null AND
	(@Dealer IS NULL OR s.EntityID = @Dealer) AND
	(@Provider IS NULL OR s.NetworkProvider like '%' + @Provider + '%' ) AND
	(@Year IS NULL OR Year(s.[Date]) = @Year) AND
	(@Month IS NULL OR Month(s.[Date]) = @Month)


	SELECT 
	COUNT(*) as TotalStock
	FROM SIMS_STOCK s
	LEFT join SIMS_Connections sc on ISNULL(sc.SIM,0) = ISNULL(s.SimNo,0) AND ISNULL(sc.BOX_SERIAL_NUMBER,0) = ISNULL(s.SimKitBoxNo,0) AND ISNULL(sc.BRICK_SERIAL_NUMBER,0) = ISNULL(s.SimKitBrickNo,0)
	WHERE sc.SIMS_ConnectionsID is null AND
	(@Dealer IS NULL OR s.EntityID = @Dealer) AND
	(@Provider IS NULL OR s.NetworkProvider like '%' + @Provider + '%' ) AND
	(@Year IS NULL OR Year(s.[Date]) = @Year) AND
	(@Month IS NULL OR Month(s.[Date]) = @Month)

END
GO