SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Manufacture_Get_Materials]
(
@ProjectID int
)

as

--Created by	: Hal Fynn
--Created date	: 2017/10/07 14:29
--Last modified : 2017/10/07 14:29

--Modified by	: Bhavesh Dabhi
--Last Modified	: 2020/01/28
--Comments		: Added required scanning field in list

SELECT
MM.LineID,
MM.DocID,
MM.ComponentOfLineID,
MM.StockID,
MM.StockCode,
MM.StockDescription,
isnull(MM.StockCode + ' - ','') + ISNULL(MM.StockDescription,'') + ' ('+
CASE WHEN STK.IsSplittable = 1 THEN
convert(varchar,MM.Splitqty)  + ' of ' + convert(varchar,isnull(MM.SplitLength,0)) + 'm x ' +  convert(varchar,isnull(MM.Splitwidth,0)) + 'm x ' + convert(varchar,isnull(MM.SplitHeight,0)) + 'm'
ELSE
convert(varchar,MM.OriginalQty)  +  ' ' + ISNULL(LUOM.Value,'')
END + ')' as [FullDescription],
MM.Qty,
MM.SplitQty,
MM.OriginalQty,
MM.SplitLength ,
MM.SplitHeight,
MM.SplitWidth,
MM.FromContainerID,
MM.ToContainerID,
STK.RequiresScanning,
isnull(cont.Value,'') as ToContainerName,
isnull(MM.Additional2,'') as Additional2,
isnull(MM.Additional3,'') as Additional3,
isnull(MM.Additional4,'') as Additional4,
MM.Additional5,
isnull(ptyp.Value,'') as Additional5Name,
isnull(MM.Comments,'') as Comments,
MM.Additional10,
isnull(st.Value,'') as Additional10Name,
ISNULL((select SerialNumber from AccStockControl where StockID = MM.StockID and DocID = MM.DocID and LineID = MM.LineID),'') as SerialNo
FROM AccMANUFACTURE_MATERIALS  MM
LEFT JOIN AccMANUFACTURE M ON MM.DocID = M.DocID
LEFT JOIN AccStock STK ON MM.StockID = STK.StockID
LEFT JOIN Lookup ptyp ON MM.Additional5 = ptyp.LookupID
LEFT JOIN Lookup LUOM ON STK.SoldBy = LUOM.LookupID
LEFT JOIN Lookup st ON MM.Additional10 = st.LookupID
LEFT JOIN LinkLookup cont ON MM.ToContainerID = cont.LinkLookupID
WHERE
(M.ProjectID = @ProjectID OR isnull(@ProjectID,0) = 0)
AND isnull(MM.IsWasted,0) = 0  
AND isnull(MM.IsByproduct,0) = 0  
ORDER BY MM.LineID
GO