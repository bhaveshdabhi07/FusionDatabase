SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Source_Register_Stock_Take](@LocationID nvarchar(max))
as
------------------------------------------------------------------
--Created By : Freddy Schlechter
--Created Date : 2020-06-04
--Modified By : Charl Wessels - van As
--Modified Date : 07/07/2021 14:53
------------------------------------------------------------------

Select
LL.Comments as [ContainerDescription],
S.Value as [Location]
From LinkLookup LL
Left Join AccMANUFACTURE_MATERIALS MM
ON MM.ToContainerID = LL.LinkLookupID
Left Join Lookup S
ON LL.LinkedTo5 = S.LookupID
Where MM.LineID IS NULL AND LL.LinkedTo5 IS NOT NULL AND
(CharIndex(',' + convert(varchar,LL.LinkedTo5) +',' ,  ',' + @LocationID + ',') > 0)
And ll.Comments IS NOT NULL
And ll.Class = 'StockContainer'

Select
LL.Comments as [ContainerDescription],
S.Value as [Location],
(CASE WHEN MM.Additional1 IS NOT NULL THEN CAST(MM.Additional1 as int) ELSE null END) as CHNrProjReceivedFrom,
(CASE WHEN MM.LineID IS NULL THEN '' ELSE MM.Additional4 + '(' + MM.Additional2 +')' END) as [PTSno],
(CASE WHEN MM.LineID IS NULL THEN '' ELSE MM.StockCode + ' - ' + MM.StockDescription END) as [Source],
'' as [Verified],
'' as [Comments]
From LinkLookup LL
Left Join AccMANUFACTURE_MATERIALS MM
ON LL.LinkLookupID = MM.ToContainerID
Left Join Lookup S
ON LL.LinkedTo5 = S.LookupID
Where
(CharIndex(',' + convert(varchar,LL.LinkedTo5) +',' ,  ',' + @LocationID + ',') > 0)
And ll.Class = 'StockContainer'
Order by [ContainerDescription], CHNrProjReceivedFrom



Select
MM.Additional4 + '(' + MM.Additional2 +')' as [PTSno],
MM.StockCode + ' - ' + MM.StockDescription as [Source]
From AccMANUFACTURE_MATERIALS MM
Where MM.ToContainerID IS NULL AND
(CharIndex(',' + convert(varchar,MM.Additional9) +',' ,  ',' + @LocationID + ',') > 0)
GO