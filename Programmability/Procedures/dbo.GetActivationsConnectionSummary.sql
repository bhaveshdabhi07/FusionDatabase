SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


	
	
CREATE PROCEDURE [dbo].[GetActivationsConnectionSummary]
@Start BIGINT = null,
@Length BIGINT = null,
@ProductType AS varchar(max) = null,
@Year AS Int = null,
@Month AS Int = null,
@Dealer AS varchar(max) = null,
@SubDealer AS varchar(max) = null
AS
/***************************************************************************
Created by        :     SHIMYON PARMAR
Created date      :     2019/03/04
Last modified by  :     BHAVESH DABHI
Last modified     :     2019/08/19
Comments          :     Optimized the query

***************************************************************************/
BEGIN
	SELECT ot.*
	FROM
	(
		SELECT cast(COUNT(*) OVER () as int) AS ROW_COUNT,
		cast(ROW_NUMBER() OVER (ORDER BY AA.NrOfConnection desc) as int) As [Key],
		* from 
		(
		Select SC.DealerID,SC.SubDealerID, E.Company as DealerName,ISNULL(hc.Company,'') as SubDealerName,Sc.NrOfConnection from 
		(select ssd.EntityID AS DealerID,ssd.SubDealerID, COUNT(1) AS NrOfConnection
		FROM SIMS_Connections A
		join SIMS_STOCK ssd on ISNULL(A.SIM,0) = ISNULL(ssd.SimNo,0) AND ISNULL(A.BOX_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBoxNo,0) AND ISNULL(A.BRICK_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBrickNo,0)
		
		WHERE 
		(@Year IS NULL OR Year(A.ACT_INC_PRT) = @Year) AND
		(@Month IS NULL OR Month(A.ACT_INC_PRT) = @Month)
		GROUP BY ssd.EntityID,ssd.SubDealerID
		)SC
		JOIN ENTITY E ON SC.DealerID = E.EntityID
		Left join Entity hc on SC.SubDealerID = hc.EntityID
		WHERE (@Dealer IS NULL OR e.Company like '%' + @Dealer + '%' ) AND
		(@SubDealer IS NULL OR e.Company like '%' + @SubDealer + '%' )

		UNION ALL

		SELECT ss.EntityID as DealerID,ss.SubDealerID,  'Unallocated' AS DealerName,'', COUNT(1) AS NrOfConnection
		from SIMS_Connections sc
		LEFT JOIN SIMS_STOCK ss ON ISNULL(sc.SIM,0) = ISNULL(ss.SimNo,0) AND ISNULL(sc.BOX_SERIAL_NUMBER,0) = ISNULL(ss.SimKitBoxNo,0) AND ISNULL(sc.BRICK_SERIAL_NUMBER,0) = ISNULL(ss.SimKitBrickNo,0)
		where (ss.SIMSStockID is null OR ss.EntityID is null) AND
		(@Dealer IS NULL OR 'Unallocated' like '%' + @Dealer + '%' ) AND
		(@Year IS NULL OR Year(sc.ACT_INC_PRT) = @Year) AND
		(@Month IS NULL OR Month(sc.ACT_INC_PRT) = @Month)
		GROUP BY ss.EntityID,ss.SubDealerID
		)AA
	) ot	
	WHERE ot.[Key] > @Start AND (ot.[Key] <= (@length + @Start) OR @Length = -1);
END
GO