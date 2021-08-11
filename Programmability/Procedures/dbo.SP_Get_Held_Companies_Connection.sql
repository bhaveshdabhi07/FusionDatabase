SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Get_Held_Companies_Connection] (@HoldingID int)
AS


/***************************************************************************
Created by		:   SHIMYON PARMAR
Created date    :	2019-04-08

***************************************************************************/


SELECT E.EntityID AS DealerID, E.COMPANY AS DealerName, ssd.SERIAL_NUMBER, ssd.SimKitBoxNo, ssd.SimKitBrickNo, ssd.SimNo
FROM SIMS_Connections A
join SIMS_STOCK ssd on A.SERIAL_NUMBER = ssd.SERIAL_NUMBER AND A.BOX_SERIAL_NUMBER = ssd.SimKitBoxNo AND A.BRICK_SERIAL_NUMBER = ssd.SimKitBrickNo
JOIN ENTITY E ON ssd.EntityID = E.EntityID
Where E.EntityID = @HoldingID;
GO