SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create view [dbo].[vwEntityPhysicalAddress] as
select max(entityaddressid) as entityaddressid, entityid 
from entityaddress
where addresstype like 'physical'
group by entityid

GO