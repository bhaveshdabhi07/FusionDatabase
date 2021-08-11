SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE procedure [dbo].[SP_Get_Held_Companies] (
@Start int,
@Length int,
@ProductType AS varchar(max) = null,
@Year AS Int = null,
@Month AS Int = null,
@Dealer AS varchar(max) = null,
@SubDealer AS varchar(max) = null,
@HoldingID int = null,
@SubDealerID int = null,
@Ids nvarchar(max) = null
)
AS

/***************************************************************************
Created by        :     Johan Beukes
Created date      :     2019-03-04
Last modified by  :     BHAVESH DABHI
Last modified     :     2019-07-30
Comments          :     Implement the pagination in the list

***************************************************************************/
SELECT ot.*
	FROM
	(
	SELECT COUNT(*) OVER () AS ROW_COUNT, 
	ROW_NUMBER() OVER (ORDER BY AA.BOX_SERIAL_NUMBER,AA.BRICK_SERIAL_NUMBER,AA.SIM) As [Key],
		* from 
		(
			SELECT E.EntityID AS DealerID, 
				cast(A.SIMS_ConnectionsID as int) as SIMS_ConnectionsID,
				A.PROVINCE,
				A.REGION_NAME,
				A.DISTRIBUTION_DATE,
				A.MSISDN,
				A.SIM,
				A.SERIAL_NUMBER,
				A.TRX_NUMBER,
				A.BOX_SERIAL_NUMBER,
				A.BRICK_SERIAL_NUMBER,
				A.ACTIVATION_DATE,
				A.TRANSACTION_TYPE_ID,
				A.ACT_INC_PRT,
				A.DT_PORT_IN,
				A.PROV_FIRST_CONN,
				A.CITY_FIRST_CONN,
				e.Company as Dealer,
				hc.Company as SubDealer
			FROM SIMS_Connections A
			LEFT JOIN SIMS_STOCK ssd on ISNULL(A.SIM,0) = ISNULL(ssd.SimNo,0) AND ISNULL(A.BOX_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBoxNo,0) AND ISNULL(A.BRICK_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBrickNo,0)
			LEFT JOIN ENTITY E ON ssd.EntityID = E.EntityID
			Left join Entity hc on ssd.SubDealerID = hc.EntityID
			Where 
			((@HoldingID IS NULL AND (E.EntityID is null OR ssd.SIMSStockID is null)) OR 
			(@HoldingID IS NOT NULL AND E.EntityID = @HoldingID AND ((@SubDealerID IS NOT NULL AND ssd.SubDealerID = @SubDealerID) OR (@SubDealerID IS NULL AND ssd.SubDealerID is null)))) AND
			 (@Ids is null OR CharIndex(',' + convert(varchar, A.SIMS_ConnectionsID) +',' ,  ',' + @Ids + ',') > 0) AND
			 (@Dealer IS NULL OR e.Company like '%' + @Dealer + '%' ) AND
			(@SubDealer IS NULL OR hc.Company like '%' + @SubDealer + '%' ) AND
			--(@ProductType IS NULL OR A.ProductType like '%' + @ProductType + '%' ) AND
			(@Year IS NULL OR Year(A.ACT_INC_PRT) = @Year) AND
			(@Month IS NULL OR Month(A.ACT_INC_PRT) = @Month)
			)AA
	) ot	
	WHERE ot.[Key] > @Start AND (ot.[Key] <= (@length + @Start) OR @Length = -1);
GO