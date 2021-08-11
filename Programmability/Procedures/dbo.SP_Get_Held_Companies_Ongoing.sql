SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Get_Held_Companies_Ongoing] (
	@HoldingID int = null,
	@Ids [IntArray] READONLY
)
AS

/***************************************************************************
Created by        :     SHIMYON PARMAR
Created date      :     2019-04-08
***************************************************************************/

--DECLARE @HoldingID INT

--SET @HoldingID = 29

DECLARE @idscount int = (select count(*) from @Ids)

SELECT E.EntityID AS DealerID, 
	cast(A.SIMS_OngoingID as int) as SIMS_ActivationsID,
	A.EntityID,
	A.HoldingCompanyID,
	A.PROVINCE,
	A.REGION_NAME,
	A.ProductSubType,
	A.ProductType,
	A.DISTRIBUTION_DATE,
	A.MSISDN,
	A.SIM,
	A.SERIAL_NUMBER,
	A.TRX_NUMBER,
	A.BOX_SERIAL_NUMBER,
	A.BRICK_SERIAL_NUMBER,
	A.ACTIVATION_DATE,
	A.COMM_MTH,
	A.COMM_EXCL,
	A.VAT,
	A.COMM_INCL,
	E.Company as Dealer,
	hc.Company as SubDealer
FROM SIMS_Ongoing A
join SIMS_STOCK ssd on A.SERIAL_NUMBER = ssd.SERIAL_NUMBER AND A.BOX_SERIAL_NUMBER = ssd.SimKitBoxNo AND A.BRICK_SERIAL_NUMBER = ssd.SimKitBrickNo
JOIN ENTITY E ON ssd.EntityID = E.EntityID
Left join Entity hc on e.AlternateCompanyID = hc.EntityID
Where (@HoldingID IS NULL OR E.EntityID = @HoldingID) AND (@idscount <= 0 OR A.SIMS_OngoingID in (select ID from @Ids))
GO