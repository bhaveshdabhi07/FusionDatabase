SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE VIEW [dbo].[V_OPPORTUNITY_LIST]
AS
SELECT     
op.OpportunityID AS ID, 
op.entityID, ent.Company, 
op.SalesConsID, 
U.Firstname + ' ' + U.Surname AS salesconsultant, 
op.StatusID, stat.Value AS status, 
op.Product, 
op.Qty, 
op.CostPrice, 
op.NextDate, 
op.SaleDate AS sellingDate, 
op.Notes, 
op.SellingPrice, 
op.DivisionID,
op.ProbabilityID,
op.GrossProfit,
prob.Value as Probability,
S.StaffPicture as StaffPicture,
(select top 1 ContactID from OpportunitiesContacts where OpportunityID = op.OpportunityID) as EntityContactID,
STUFF((SELECT ',' + cast(entcont.FirstName+' '+entcont.Surname as varchar(200))
FROM OpportunitiesContacts oppcont
join EntityContact entcont
on oppcont.ContactID = entcont.EntityContactID
where oppcont.OpportunityID = op.OpportunityID
order by entcont.Firstname,entcont.Surname
FOR XML PATH ('')), 1, 1, '') as Contacts,

(SELECT entcont.Email
FROM OpportunitiesContacts oppcont
join EntityContact entcont
on oppcont.ContactID = entcont.EntityContactID
where oppcont.OpportunityID = op.OpportunityID
) as Email

FROM         dbo.Opportunities AS op 
LEFT JOIN dbo.Entity AS ent ON op.entityID = ent.EntityID 
LEFT JOIN dbo.Users AS U ON op.SalesConsID = U.UserID 
LEFT JOIN dbo.Staff AS S ON U.StaffID = S.StaffID
LEFT JOIN dbo.Lookup AS stat ON op.StatusID = stat.LookupID
LEFT JOIN dbo.Lookup as prob on op.ProbabilityID = prob.LookupID

GO