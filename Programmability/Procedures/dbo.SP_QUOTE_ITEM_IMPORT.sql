SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE procedure [dbo].[SP_QUOTE_ITEM_IMPORT] (@DocID INT, @ContainerID INT,@PriceCategoryID INT, @SCodes VARCHAR(8000), @SQTYs VARCHAR(8000))

AS


/***************************************************************************

Created by        :     Dylan Auton

Created date      :     2018/10/26

Last modified by  :     Bhavesh Dabhi

Last modified     :     2018/11/05

 

***************************************************************************/

 

 

--TEST VARS

--DECLARE @DocID INT

--DECLARE @SCodes VARCHAR(8000)

--DECLARE @SQTYs VARCHAR(8000)

--DECLARE @ContainerID INT

 

DECLARE @TEMPStock TABLE

(

      StockCode VARCHAR(1000),

      QTY INT

)

 

DECLARE @ERROR VARCHAR(8000)

 

--SET @DocID = 76563

--SET @ContainerID  = 1

--SET @SCodes = 'tyui01,SS-SHT-00074,CAT-TRO-00271,VEG001,BEE001,CAN001'

--SET @SQTYs = '1,1,2,1,3,6'

 

--BOTH COMMA DELIMETED STRINGS MUST BE IN THE SAME ORDER

 

SET @Error = isnull(@Error,'') + char(13) + ISNULL(

(SELECT CASE WHEN ISNULL((SELECT CM.DocID FROM COST_ESTIMATE_MASTER CM WHERE CM.DocID = @DocID),0) = 0 THEN 'Quote Not Found' END),'')

 

SET @Error = isnull(@Error,'') + char(13) + ISNULL(

(SELECT CASE WHEN ISNULL((SELECT LinkLookupID FROm linkLookup WHERE LinkedTo = (SELECT DivisionID FROM COST_ESTIMATE_MASTER CM WHERE CM.DocID = @DocID) AND LinkLookupID = @ContainerID),0) = 0 THEN 'Invalid Container Setup' END),'')

 

 

;WITH CTECodes(DataItem, String) AS

(

    SELECT

        LEFT(@SCodes, CHARINDEX(',', @SCodes + ',') - 1),

        STUFF(@SCodes, 1, CHARINDEX(',', @SCodes + ','), '')

   

    UNION all

 

    SELECT

        LEFT(String, CHARINDEX(',', String + ',') - 1),

        STUFF(String, 1, CHARINDEX(',', String + ','), '')

    FROM CTECodes

    WHERE

        String > ''

)

,CTEQTY(DataItem, String) AS

(

    SELECT

        LEFT(@SQTYs, CHARINDEX(',', @SQTYs + ',') - 1),

        STUFF(@SQTYs, 1, CHARINDEX(',', @SQTYs + ','), '')

   

    UNION all

 

    SELECT

        LEFT(String, CHARINDEX(',', String + ',') - 1),

        STUFF(String, 1, CHARINDEX(',', String + ','), '')

    FROM CTEQTY

    WHERE

        String > ''

)

 

INSERT INTO @TEMPStock

SELECT

      C.DataItem,

      Q.DataItem

FROM (SELECT ROW_NUMBER() OVER(ORDER BY (SELECT NULL))AS R, DataItem FROM CTECodes) C

LEFT JOIN (SELECT ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) AS R, DataItem FROM CTEQTY) Q

      ON Q.R = C.R

 

SET @Error = isnull(@Error,'') + char(13) + ISNULL(

(SELECT TOP 1

      'Could Not Match Stock Code "' + T.StockCode + '"'

FROM @TEMPStock T

LEFT JOIN AccStock S

      ON T.StockCode = S.StockCode

WHERE S.StockID IS NULL), '')

 

 

 

IF replace(isnull(@Error,''),char(13),'') = ''

BEGIN

 

      INSERT INTO COST_ESTIMATE_DETAIL (DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, CostPriceEx, PriceEx,DiscPerc, TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, ContainerID, Rank, DivisionID)

      SELECT

            CEM.DocID,

            S.StockID,

            S.StockCode,

            S.StockDescription,

            TS.QTY,

            @PriceCategoryID,

            ISNULL(SP.CostPriceEx,0),

            CASE WHEN SP.UseCostPlusMethod = 1 THEN

                  ISNULL((ISNULL(SP.CostPriceEx,0) * ISNULL(SP.Markup,0)) * ((ISNULL(SP.WastePerc,0) / 100) + 1),0)

            ELSE

                   ISNULL(ISNULL(SP.SellingPriceEx,0) * ((ISNULL(SP.WastePerc,0) / 100) + 1),0)

            END,

			0,

            S.TaxTypeID,

            ISNULL(TT.TaxPercentage,0),

            SP.IsMarginBased,

            SP.Markup,

            SP.WastePerc,

            @ContainerID,

            ROW_NUMBER() OVER(ORDER BY CEM.DocID),

            CEM.DivisionID

      FROM COST_ESTIMATE_MASTER CEM

      CROSS JOIN @TEMPStock TS

      LEFT JOIN AccStock S

            ON S.StockCode = TS.StockCode

      LEFT JOIN (SELECT MAX(StockPriceId) AS StockPriceId, StockID, DivisionId FROM AccStockPrice GROUP BY  StockID, DivisionId ) SPC

            ON SpC.StockId = S.StockID

                  AND SPC.DivisionId = CEM.DivisionID

      LEFT JOIN AccStockPrice SP

            ON SPC.StockPriceId = SP.StockPriceId

      LEFT JOIN AccTaxType TT

            ON TT.TaxTypeID = S.TaxTypeID

      WHERE CEM.DocID = @DocID

                  AND TS.QTY > 0

 SELECT ''

END

ELSE

BEGIN

      SELECT @Error

END
GO