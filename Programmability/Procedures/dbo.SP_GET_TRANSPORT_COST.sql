SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GET_TRANSPORT_COST]
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi 
Created date      :     2020/02/21
Last modified by  :     Bhavesh Dabhi 
Last modified     :     2020/03/05
Comments		  :		Added Transport Type ID for tabs
***************************************************************************/
select 
ISNULL(tc.TransportCostID,0) as TransportCostID,
ll.LookupID as XAxisZoneID,
l.LookupID as YAxizZoneID,
l.Value as YAxisZone,
ll.Value as XAxisZone,
Convert(decimal(18,2),ISNULL(tc.CostPriceEx,0)) as CostPriceEx,
tt.LookupID as TransportTypeID
 from
Lookup l 
CROSS JOIN lookup ll 
CROSS JOIN (select * from Lookup where Class = 'TransportType') tt
left join AccTranportCost tc on l.LookupID = tc.YAxizZoneID AND ll.LookupID = tc.XAxisZoneID AND tt.LookupID = tc.TransportTypeID
where l.Class = 'AxisZone' AND ll.Class = 'AxisZone'
GO