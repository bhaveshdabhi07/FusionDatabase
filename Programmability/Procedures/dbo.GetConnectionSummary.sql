SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[GetConnectionSummary]
AS
/***************************************************************************
Created by        :     SHIMYON PARMAR
Created date      :     2019/03/04
***************************************************************************/
BEGIN
	SET NOCOUNT ON;
   
	SELECT E.EntityID AS DealerID, E.COMPANY AS DealerName, COUNT(1) AS NrOfConnection
	FROM SIMS_Connections A
	join SIMS_STOCK ssd on ISNULL(A.SERIAL_NUMBER,0) = ISNULL(ssd.SimNo,0) AND ISNULL(A.BOX_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBoxNo,0) AND ISNULL(A.BRICK_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBrickNo,0)
	JOIN ENTITY E ON ssd.EntityID = E.EntityID
	GROUP BY E.EntityID, E.COMPANY;
END
GO