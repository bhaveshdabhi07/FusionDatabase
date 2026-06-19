SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE     VIEW [dbo].[V_INVOICE_LIST]
AS
select 
invmaster.DocID,
cast(invmaster.DocNo as int) as DocNo, 
invmaster.EntityID,

ent.Company,
InvStatus.LookupID as DocStatusID ,
invmaster.DocStatus,
invmaster.DateCompleted,
invmaster.DateCreated,
invmaster.DocType,
salrep.FirstName,
invmaster.SalesRepID,
salrep.Surname,
invmaster.Descr,
invmaster.DivisionID,
div.Value,
invmaster.ROE,
invmaster.CreatedBy,
usr.FirstName as CFname,
usr.Surname as CSname,
invmaster.Currency,
invmaster.AttentionOf,
entcont.FirstName + ' ' + entcont.Surname as AttentionOfName,
invmaster.Tax,
invmaster.ClientPO,
SUM(invitem.PriceEx * invitem.Qty * ((100 - (ISNULL(invitem.DiscPerc, 0))) / 100)) as TotalExcl,
SUM(invitem.PriceEx * invitem.Qty * (((100 - (ISNULL(invitem.DiscPerc, 0))) / 100) * (invitem.Tax / 100 + 1))) as TotalIncl,
invmaster.ProjectID as ProjectID,
invmaster.Memo,
ent.accountnum as AccountNo
from DEBTOR_MASTER invmaster
Left join  Entity ent
on invmaster.EntityID = ent.EntityID
Left join  EntityContact entcont
on invmaster.AttentionOf = entcont.EntityContactID
Left join Users salrep
on invmaster.SalesRepID = salrep.UserID
left join DEBTOR_DETAIL invitem
on invmaster.DocID = invitem.DocID
left join Lookup div
on  invmaster.DivisionID = div.LookupID
left join (Select * From Lookup Where Class = 'InvoiceStatus') InvStatus
on  invmaster.DocStatus = InvStatus.Value
left join Users usr
on invmaster.CreatedBy = usr.UserID
group by  invmaster.DocID,invmaster.DocNo,invmaster.EntityID, ent.Company, invmaster.DocStatus, invmaster.DateCompleted,invmaster.DateCreated, 
salrep.FirstName,salrep.Surname,invmaster.Descr,div.Value,invmaster.ROE
,invmaster.CreatedBy,invmaster.Currency,invmaster.SalesRepID,invmaster.DivisionID,InvStatus.LookupID
,usr.FirstName,usr.Surname,ent.accountnum,
invmaster.AttentionOf,entcont.FirstName,entcont.Surname,invmaster.Tax,invmaster.ClientPO,invmaster.DocType,invmaster.ProjectID,invmaster.Memo
GO