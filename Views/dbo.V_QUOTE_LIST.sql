SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE     View [dbo].[V_QUOTE_LIST]
AS
select 
qtmaster.DocID, 
--Added Quote Revision Handling into DocID field
left('00000000', 8- len(CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) ELSE  qtmaster.DocID END)) + convert(varchar,CASE WHEN isnull(qtmaster.Revision,0) > 0 then isnull(qtmaster.PreviousDocID,qtmaster.DocID) ELSE  qtmaster.DocID END) as [DocNo],
qtmaster.EntityID, 
ent_cont.EntityContactID,
ent.Company, 
ent.accountnum,
ent_cont.FirstName AS EntFirstName, 
ent_cont.Surname AS EntSurname, 
ent_cont.Email, 
QStatus.LookupID as DocStatusID ,
qtmaster.DocStatus, 
qtmaster.DateCompleted,
qtmaster.DateCreated, 
salrep.FirstName,
qtmaster.SalesRepID,
SALCO.StaffID as [SalesConsID],
SALCO.Firstname + ' ' + SALCO.Surname as [SalesCons],
salrep.Surname,
qtmaster.Descr,
qtmaster.DivisionID,
div.Value,
qtmaster.ROE, 
qtmaster.RevisedToDoc,
qtmaster.Revision ,
qtmaster.CreatedBy,
usr.FirstName as CFname,
usr.Surname as CSname,
qtmaster.Currency,
qtmaster.MasterAssetID,
qtmaster.AttentionOf,
(CASE WHEN qtmaster.TaxTypeID IS NULL THEN ISNULL(TT.TaxPercentage,TTT.TaxPercentage) ELSE qtmaster.Tax END) as Tax,
qtmaster.ClientPO,
qtmaster.QuoteType,
QT.Value QuoteTypeName,
isnull(QT.Colour,'#000000') QuoteTypeColor,
SUM(qtitem.PriceEx * qtitem.Qty* ((100 - (qtitem.DiscPerc)) / 100)) as TotalExcl,
SUM(qtitem.PriceEx * qtitem.Qty * ((100 - (qtitem.DiscPerc)) / 100)* ((CASE WHEN qtitem.TaxTypeID IS NULL THEN ISNULL(TT.TaxPercentage,TTT.TaxPercentage) ELSE qtitem.Tax END) / 100 + 1)) as TotalIncl,
SUM(qtitem.CostPriceEx * qtitem.Qty) as TotalCost,
ISNULL(dc.Company,'') as DealerClient,
ISNULL(dcc.FirstName +' '+ dcc.Surname,'') as DealerContact,
usrM.FirstName +' '+usrM.Surname as ModifiedBy,
qtmaster.ProjectID,
qtmaster.B2BDealerClientID,
stf.StaffPicture as StaffPic,
qtmaster.ExportedDoc as SalesOrderNumber,
qtmaster.QuoteForID,
QF.Value as QuoteFor,
qtmaster.QuoteSourceID,
QS.Value as QuoteSource,
qtmaster.EndDate,
qtmaster.TaxTypeID,
qtmaster.Memo,
qtmaster.TermCondition,
qtmaster.ScopeOfWork,
qtmaster.[Address],
qtmaster.City,
qtmaster.Country,
qtmaster.Region,
qtmaster.Code,
qtmaster.PipelineLeadFromId,
ent.LegalName,
qtmaster.B2BDealerContactID,
qtmaster.accCostOther1,
qtmaster.accCostOther2,
qtmaster.accCostOther3,
qtmaster.accCostOther4,
qtmaster.accCostOther5,
qtmaster.accCostOther6,
va.Firstname + ' ' + va.Surname as ValueAddRep,
ts.Firstname + ' ' + ts.Surname as TeleSalesRep,
sr.Firstname + ' ' + sr.Surname as SolutionRep,
vas.StaffPicture as ValueAddRepPic,
tss.StaffPicture as TeleSalesRepPic,
srs.StaffPicture as SolutionRepPic,
qtmaster.ValueAddRepID,
qtmaster.TeleSalesRepID,
qtmaster.SolutionRepID,
qtmaster.OrderTypeID,
qtmaster.OrderTypeID2,
OT.Value as OrderType,
OTT.Value as OrderType2,
qtmaster.IsQlinkEdit,
qtmaster.TicketID
from COST_ESTIMATE_MASTER qtmaster
join  Entity ent
on qtmaster.EntityID = ent.EntityID
Left Join Staff SALCO
ON ent.SalesConsID = SALCO.StaffID
left join EntityContact ent_cont
on qtmaster.AttentionOf = ent_cont.EntityContactID
left join Users salrep
on qtmaster.SalesRepID = salrep.UserID
left join Staff stf
on salrep.staffid = stf.StaffID
left join Users va
on qtmaster.ValueAddRepID = va.StaffID
left join Staff vas
on va.staffid = vas.StaffID
left join Users ts
on qtmaster.TeleSalesRepID = ts.StaffID
left join Staff tss
on ts.staffid = tss.StaffID
left join Users sr
on qtmaster.SolutionRepID = sr.StaffID
left join Staff srs
on sr.staffid = srs.StaffID
left join COST_ESTIMATE_DETAIL qtitem
on qtmaster.DocID = qtitem.DocID
LEFT JOIN AccTaxType TT 
	ON ent.TaxTypeID = TT.TaxTypeID 
LEFT JOIN AccTaxType TTT 
	ON  TTT.IsDefault = 1 
left join Lookup div
on  qtmaster.DivisionID = div.LookupID
left join (select * from Lookup where Class = 'QuoteStatus') QStatus
on  qtmaster.DocStatus = QStatus.Value
left join Lookup QF
on  qtmaster.QuoteForID = QF.LookupID
left join Lookup OT
on  qtmaster.OrderTypeID = OT.LookupID
left join Lookup OTT
on  qtmaster.OrderTypeID2 = OTT.LookupID
left join Lookup QS
on  qtmaster.QuoteSourceID = QS.LookupID
left join Lookup QT
on  qtmaster.QuoteType = QT.LookupID
left join Users usr
on qtmaster.CreatedBy = usr.UserID
left join Users usrM
on qtmaster.ModifiedBy = usrM.UserID
left join B2B_DealerClients dc
on qtmaster.B2BDealerClientID = dc.DealerClientID
left join B2B_DealerContacts dcc
on qtmaster.B2BDealerContactID = dcc.DealerContactID
left join (select * from Projects where isJob = 1) p
on qtmaster.ProjectID = p.ProjectID
where QStatus.Class = 'QuoteStatus'
group by  qtmaster.DocID,qtmaster.EntityID, ent_cont.EntityContactID, ent.Company,ent.accountnum, ent_cont.FirstName, ent_cont.Surname, ent_cont.Email, qtmaster.DocStatus, qtmaster.DateCompleted,qtmaster.DateCreated, 
salrep.FirstName,salrep.Surname,qtmaster.Descr,div.Value,qtmaster.ROE,qtmaster.Revision,qtmaster.QuoteForID,qtmaster.QuoteSourceID,QF.Value,QS.Value
,qtmaster.CreatedBy,qtmaster.Currency,qtmaster.SalesRepID,qtmaster.DivisionID,QStatus.LookupID
,usr.FirstName,usr.Surname,qtmaster.ExportedDoc,
qtmaster.AttentionOf,qtmaster.Tax,TT.TaxPercentage,TTT.TaxPercentage,qtmaster.TaxTypeID,qtmaster.ClientPO,qtmaster.QuoteType,QT.Value,QT.Colour,qtmaster.MasterAssetID,qtmaster.RevisedToDoc,
dc.Company,dcc.FirstName,dcc.Surname,usrM.FirstName,usrM.Surname,PreviousDocID,qtmaster.ProjectID,qtmaster.B2BDealerClientID,stf.StaffPicture,
qtmaster.EndDate,
qtmaster.TaxTypeID,
qtmaster.Memo,
qtmaster.TermCondition,
qtmaster.ScopeOfWork,
qtmaster.[Address],
qtmaster.City,
qtmaster.Country,
qtmaster.Region,
qtmaster.Code,
qtmaster.PipelineLeadFromId,
ent.LegalName,
qtmaster.B2BDealerContactID,
qtmaster.accCostOther1,
qtmaster.accCostOther2,
qtmaster.accCostOther3,
qtmaster.accCostOther4,
qtmaster.accCostOther5,
qtmaster.accCostOther6,
va.Firstname,
va.Surname,
ts.Firstname,
ts.Surname,
sr.Firstname,
sr.Surname,
vas.StaffPicture,
tss.StaffPicture,
srs.StaffPicture,
qtmaster.ValueAddRepID,
qtmaster.TeleSalesRepID,
qtmaster.SolutionRepID,
qtmaster.OrderTypeID,
qtmaster.OrderTypeID2,
OT.Value,
OTT.Value,
SALCO.StaffID,
SALCO.Firstname,
SALCO.Surname,
qtmaster.IsQlinkEdit,
qtmaster.TicketID
GO