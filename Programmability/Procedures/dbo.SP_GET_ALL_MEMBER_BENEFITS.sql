SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GET_ALL_MEMBER_BENEFITS]
AS

Select Distinct
MB.MemberBenefitID,
MB.MemberTypeID,
mt.Value as MemberType,
MB.MedicalTypeID,
md.Value as MedicalType,
MB.Period,
MB.StartDate,
MB.EndDate,
MB.Allocated,
SUM(ISNULL(SP.PaymentAmount,0)) as ClaimToDate,
MB.NoOfDependents,
ec.FirstName + ' ' + ec.Surname as MemberName,
m.MemberNo
From MemberBenefits MB
join Member m on MB.MemberID= m.MemberID
join EntityContact ec on m.EntityContactID = ec.EntityContactID
join Lookup mt on MB.MemberTypeID = mt.LookupID
join Lookup md on MB.MedicalTypeID = md.LookupID
Left Join Practitioner P
ON MB.MedicalTypeID = P.MedicalTypeID
Left Join (select SPP.MemberID,SPP.PractitionerID,SPP.PaymentAmount from SBF_CLAIM_PAYMENT SPP Join SBF_CLAIM_MASTER SM ON SPP.ClaimID = SM.ClaimID where SM.Status = 'Claim Processed') SP
ON SP.MemberID = MB.MemberID AND SP.PractitionerID = P.PractitionerID
group by MB.MemberBenefitID,
MB.MemberTypeID,
ec.FirstName,
ec.Surname,
M.MemberNo,
mt.Value,
MB.MedicalTypeID,
md.Value,
MB.Period,
MB.StartDate,
MB.EndDate,
MB.Allocated,
MB.ClaimToDate,
MB.NoOfDependents
order by MemberNo, MB.Period
GO