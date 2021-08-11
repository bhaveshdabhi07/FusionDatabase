SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_GET_Online_Claim_Details]
AS
select 
em.DocID,
em.DocNo,
em.CreatedBy,
em.DateCreated,
em.DateCompleted,
em.DocType,
em.DocStatus,
em.ClientPO,
em.Memo,
em.SupplierName,
em.StockID,
em.StockCode,
em.StockDescription,
em.Currency,
em.ROE,
em.Qty,
em.Length,
em.SerialNumber,
(CASE WHEN em.Tax > 0 THEN (em.CostPriceEx * ((100 + em.Tax) / 100)) ELSE em.CostPriceEx END) as CostPriceEx,
em.PriceEx,
em.Tax,
em.DocumentName,
em.BillingStatus,
em.ActualClaimDate,
u.FirstName +' '+u.Surname as CreatedName,
s.StaffPicture as StaffPic,
AU.FirstName + ' '+AU.Surname as AuthorisedName,
D.Value as DivisionName,
E.Company as ClientName,
P.ProjectName as ProjectName,
JD.Value as JobDepartmentName,
em.ApprComments,
em.Appr1,
em.Appr2,
em.Appr3,
AP1.StaffPicture as StaffPictureAppr1,
AP2.StaffPicture as StaffPictureAppr2,
AP3.StaffPicture as StaffPictureAppr3,
AP1.Firstname +' '+AP1.Surname as Appr1Name,
AP2.Firstname +' '+AP2.Surname as Appr2Name,
AP3.Firstname +' '+AP3.Surname as Appr3Name,
em.isAppr1,
em.isAppr2,
em.isAppr3
from EXPENDITURE_MASTER em
LEFT JOIN Users u on em.CreatedBy = u.UserID
LEFT JOIN Staff s on u.StaffID = s.StaffID
LEFT JOIN Users AU on em.ProcessedBy = AU.UserID
LEFT JOIN Lookup D on em.DivisionID = D.LookupID
LEFT JOIN Projects P on em.ProjectID = P.ProjectID
LEFT JOIN Lookup JD on em.JobDepartmentID = JD.LookupID
LEFT JOIN Entity E on em.ClientID = E.EntityID
LEFT JOIN Staff AP1 on em.Appr1 = AP1.StaffID
LEFT JOIN Staff AP2 on em.Appr2 = AP2.StaffID
LEFT JOIN Staff AP3 on em.Appr3 = AP3.StaffID
GO