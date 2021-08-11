SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create view [dbo].[vwNumContacts] as
select entityid, count(*) as num from entitycontact group by entityid
GO