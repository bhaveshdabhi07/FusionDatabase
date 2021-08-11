SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE VIEW [dbo].[V_WidgetClaimPendingDetails]
AS
select 
em.DocID,
e.Company,
p.ProjectName,
u.FirstName +' '+u.Surname as CreatedByName,
em.DateCreated,
((CASE When em.Tax > 0 THEN (em.CostPriceEx * ((100 + em.Tax) / 100)) ELSE em.CostPriceEx END) * em.Qty) as Total,
em.Appr1,
em.Appr2,
em.Appr3
 from EXPENDITURE_MASTER em
join Entity e on em.ClientID = e.EntityID
join Projects p on em.ProjectID = p.ProjectID
join Users u on em.CreatedBy = u.UserID
where LOWER(em.DocType) = 'expense claim' AND em.DocStatus = 'Pending'
GO