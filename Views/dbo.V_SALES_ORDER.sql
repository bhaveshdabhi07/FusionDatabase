SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_SALES_ORDER]
AS
SELECT DM.DocID,
DocType as [DocType],
left('00000000', 8- len(DM.DocNo)) + convert(varchar,DM.DocNo) as [DocNo],DM.DivisionID,
Ldiv.Value as [Division], E.EntityID,
case when isnull(DM.UseEC,0) = 0 then E.Company ELSE EC.Contact END as [Client], DM.AttentionOf,[Attn],
DM.ProjectID,
E.accountnum[AccountNum],
DM.CreatedBy as [CreatedByID],[Created By]as [CreatedBy],
P.ProjectName  as [Project],
isnull(DM.Memo,'') as Notes,
convert(varchar,DateCreated ,111)as [DateCreated],
convert(varchar, DateCompleted, 111) as [DocDate],
DocStatus as [Status],
[Sales Consultant] as [SalesConsultant],DM.SalesRepID as[SalesConsID],
DM.Currency,DM.ClientPO,
convert(varchar,cast(DM.ROE as money),1) as [ROE],
convert(varchar,CASE doctype when 'Credit Note' then -1 ELSE 1 END * [Total Ex. VAT],1) as [TotalExVAT],
convert(varchar,CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Incl. VAT] - [Total Ex. VAT]),1) as [TotalVAT],
convert(varchar,CASE doctype when 'Credit Note' then -1 ELSE 1 END * cast([Total Incl. VAT]   as money),1)  as [TotalInclVAT],
convert(varchar,CASE doctype when 'Credit Note' then -1 ELSE 1 END * cast([Est. Cost] as money),1) as [EstCost]
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT EntityID,
    case when ltrim(isnull(Accountnum,'')) not like '' then ltrim(isnull(Accountnum,'') + ' - ' + Company) else company end as [Company],
        isnull(accountnum,'') as [AccountNum] FROM Entity) E
ON DM.EntityID = E.EntityID AND isnull(DM.useEC,0) = 0
LEFT JOIN (SELECT EntityContactID, rtrim(ltrim(isnull(Accountnum,'') + ' '+ isnull(Firstname,'') + ' ' + isnull(surname,''))) as [Contact] FROM EntityContact) EC
ON DM.Entityid = EC.EntityContactID AND isnull(DM.useEC,0) = 1
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Sales Consultant] FROM Users) U
On DM.SalesRepID = U.StaffID
LEFT JOIN (SELECT DocID, convert(money,Sum(round(PriceEx * Qty * ((100 - isnull(Discperc,0) )/100),2))) as [Total Ex. VAT],
             round(round(cast(sum(round((case isnull(Tax, 0)  when 0 then PriceEx else  (PriceEx + PriceEx * Tax/100)  end ) / case PriceEx when 0 then 1 else priceex end,2) * round(PriceEx * qty * ((100 - isnull(discperc,0))/100),2)) as money),3),2) as [Total Incl. VAT],
             Cast(sum(isnull(CostPriceEx,0) * qty) as money) as [Est. Cost],
             convert(money,(Sum(PriceEx * Qty * (( isnull(Discperc,0) )/100)))) as [Total Discount]
             FROM DEBTOR_DETAIL Group by Docid) DD
ON DM.DocID = DD.Docid
LEFT JOIN (SELECT MAX(StockID) as [StockID], DocID, StockDescription FROM DEBTOR_DETAIL where  stockid = -5 group by docid, stockdescription ) SD
ON DM.DocID = SD.DocID
LEFT JOIN (SELECT ProjectID, ProjectName From Projects) P
ON DM.ProjectID = P.ProjectID

LEFT JOIN (SELECT LookupID, Value FROM Lookup) LDiv
ON DM.DivisionID = LDiv.LookupID
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(surname,'') as [Created By], UserID From Users) Usr
ON DM.CreatedBy = Usr.UserID
left join (SELECT Entitycontactid, isnull(firstname,'') + ' ' + isnull(Surname,'') as [Attn] FROM  EntityContact) Att on Att.EntityContactid = DM.AttentionOf
GO