SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   VIEW [dbo].[V_CREDITOR_LIST]
AS
select 
invmaster.DocID,cast(invmaster.DocNo as int) as DocNo, invmaster.EntityID,ent.Company,InvStatus.LookupID as DocStatusID ,
invmaster.DocStatus, invmaster.DateCompleted,invmaster.DateCreated,invmaster.DocType,
salrep.FirstName,invmaster.SalesRepID,salrep.Surname,invmaster.Descr,
invmaster.DivisionID,div.Value,invmaster.ROE,
invmaster.CreatedBy,usr.FirstName as CFname,usr.Surname as CSname,invmaster.Currency,
invmaster.AttentionOf,invmaster.Tax,invmaster.ClientPO,invmaster.CEDocID,
SUM(invitem.PriceEx * invitem.Qty * ((100 - (ISNULL(invitem.DiscPerc, 0))) / 100)) as TotalExcl,
SUM(invitem.PriceEx * invitem.Qty * (((100 - (ISNULL(invitem.DiscPerc, 0))) / 100) * (invitem.Tax / 100 + 1))) as TotalIncl
,invmaster.ProjectID,
oth1.Value as CreditorOther1Name,oth2.Value as CreditorOther2Name,oth3.Value as CreditorOther3Name,invmaster.CreditorOther4,invmaster.CreditorOther5,invmaster.CreditorOther6,invmaster.CreditorOther7,invmaster.CreditorOther8,invmaster.CreditorOther9
from CREDITOR_MASTER invmaster
join  Entity ent
on invmaster.EntityID = ent.EntityID
left join Users salrep
on invmaster.SalesRepID = salrep.UserID
left join CREDITOR_DETAIL invitem
on invmaster.DocID = invitem.DocID
left join Lookup div
on  invmaster.DivisionID = div.LookupID
left join (select * from Lookup where Class = 'CreditorStatus') InvStatus
on  invmaster.DocStatus = InvStatus.Value
left join Users usr
on invmaster.CreatedBy = usr.UserID
left join Lookup oth1 on oth1.LookupID = invmaster.CreditorOther1
left join Lookup oth2 on oth2.LookupID = invmaster.CreditorOther2
left join Lookup oth3 on oth3.LookupID = invmaster.CreditorOther3
group by  invmaster.DocID,invmaster.DocNo,invmaster.EntityID, ent.Company, invmaster.DocStatus, invmaster.DateCompleted,invmaster.DateCreated, 
salrep.FirstName,salrep.Surname,invmaster.Descr,div.Value,invmaster.ROE,invmaster.CEDocID
,invmaster.CreatedBy,invmaster.Currency,invmaster.SalesRepID,invmaster.DivisionID,InvStatus.LookupID
,usr.FirstName,usr.Surname,
invmaster.AttentionOf,invmaster.Tax,invmaster.ClientPO,invmaster.DocType,invmaster.ProjectID,
oth1.Value,oth2.Value,oth3.Value,invmaster.CreditorOther4,invmaster.CreditorOther5,invmaster.CreditorOther6,invmaster.CreditorOther7,invmaster.CreditorOther8,invmaster.CreditorOther9
GO