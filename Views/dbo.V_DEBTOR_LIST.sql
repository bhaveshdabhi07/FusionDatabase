SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[V_DEBTOR_LIST]
AS
select 
invmaster.DocID, invmaster.EntityID,ent.Company,invmaster.DocStatus, invmaster.DateCompleted,invmaster.DateCreated, 
salrep.FirstName,invmaster.SalesRepID,salrep.Surname,invmaster.Descr,invmaster.DivisionID,div.Value,invmaster.ROE,
invmaster.CreatedBy,usr.FirstName as CFname,usr.Surname as CSname,invmaster.Currency,invmaster.DocType,
invmaster.AttentionOf,invmaster.Tax,invmaster.ClientPO,
SUM(qtitem.PriceEx * qtitem.Qty * ((100 - (qtitem.DiscPerc)) / 100)) as TotalExcl,
SUM(qtitem.PriceEx * qtitem.Qty * (((100 - (qtitem.DiscPerc)) / 100) * (qtitem.Tax / 100 + 1))) as TotalIncl,
ISNULL(invmaster.POS,0) as IsPOS,
invmaster.CEDocID
from DEBTOR_MASTER invmaster
join Entity ent
on invmaster.EntityID = ent.EntityID
join Users salrep
on invmaster.SalesRepID = salrep.UserID
left join DEBTOR_DETAIL qtitem
on invmaster.DocID = qtitem.DocID
left join Lookup div
on  invmaster.DivisionID = div.LookupID
left join Users usr
on invmaster.CreatedBy = usr.UserID
group by  invmaster.DocID,invmaster.EntityID, ent.Company, invmaster.DocStatus, invmaster.DateCompleted,invmaster.DateCreated, 
salrep.FirstName,salrep.Surname,invmaster.Descr,div.Value,invmaster.ROE
,invmaster.CreatedBy,invmaster.Currency,invmaster.SalesRepID,invmaster.DivisionID
,usr.FirstName,usr.Surname,
invmaster.AttentionOf,invmaster.Tax,invmaster.ClientPO,invmaster.DocType,invmaster.POS,invmaster.CEDocID
GO