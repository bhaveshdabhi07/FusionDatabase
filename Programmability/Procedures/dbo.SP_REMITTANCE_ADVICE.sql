SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_REMITTANCE_ADVICE]
(
@MemberIDs nvarchar(max),
@PractitionerIDs nvarchar(max),
@StartDate datetime,
@EndDate datetime
)
AS
Select
cm.ClaimID,
cm.ClaimDate,
cm.ProcessDate,
ISNULL(m.MemberNo,'') as MemberNo,
m.MemberID,
ec.FirstName,
ec.Surname,
ec.Initials,
ec.Email,
ec.Address1,
ec.Address2,
ec.Address3,
ec.Code,
ec.City,
ec.Country,
p.PractitionerID,
p.PractitionerCode as PracticeCode,
p.DoctorsName,
p.PracticeName as PractitionerName,
p.Email as PractEmail,
p.Address1 as PAddress1,
p.Address2 as PAddress2,
p.Address3 as PAddress3,
P.Code as PCode,
P.City as PCity,
P.Country as PCountry,
cm.Reference,
cm.Comments,
ISNULL(cm.ClaimAmount,0) as ClaimAmount,
ISNULL(sbp.PaymentAmount,0) as PaymentAmount,
(CASE WHEN ISNULL(cm.ClaimAmount,0) - ISNULL(sbp.PaymentAmount,0) > 0 THEN ISNULL(cm.ClaimAmount,0) - ISNULL(sbp.PaymentAmount,0) ELSE 0 END) MemberContribution,
sbp.PaymentTo,
sbp.PaymentDate as PaymentDate
From SBF_CLAIM_MASTER cm
Left join SBF_CLAIM_PAYMENT sbp on cm.ClaimID=sbp.ClaimID
Left Join Member m on cm.MemberID = m.MemberID
Left Join EntityContact ec on m.EntityContactID = ec.EntityContactID
Left Join Practitioner p on cm.PractitionerID = p.PractitionerID
where 
(@MemberIDs is null OR CharIndex(',' + convert(varchar,cm.MemberID) +',' ,  ',' + @MemberIDs + ',') > 0) 
AND (@PractitionerIDs is null OR CharIndex(',' + convert(varchar,cm.PractitionerID) +',' ,  ',' + @PractitionerIDs + ',') > 0) 
AND (@StartDate IS NULL OR CAST(cm.ClaimDate as date) >= @StartDate)
AND (@EndDate IS NULL OR CAST(cm.ClaimDate as date) <= @EndDate)
GO