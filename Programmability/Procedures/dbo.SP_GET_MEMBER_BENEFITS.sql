SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GET_MEMBER_BENEFITS]
(@ClaimDate datetime = null,
@MemberID int)
AS
select 
b.MemberBenefitID,
b.MemberTypeID,
m.Value as MemberType,
b.MedicalTypeID,
md.Value as MedicalType,
b.Period,
b.StartDate,
b.EndDate,
b.Allocated,
SUM(ISNULL(cp.PaymentAmount,0)) as ClaimToDate,
b.NoOfDependents
from MemberBenefits b
join Lookup m on b.MemberTypeID = m.LookupID
join Lookup md on b.MedicalTypeID = md.LookupID
left join Practitioner p on b.MedicalTypeID = p.MedicalTypeID
left join SBF_CLAIM_PAYMENT cp on b.MemberID = cp.MemberID AND p.PractitionerID = cp.PractitionerID
where b.MemberID = @MemberID 
AND (@ClaimDate IS NULL OR (CAST(@ClaimDate as date) >= CAST(b.StartDate as date) AND CAST(@ClaimDate as date) <= CAST(b.EndDate as date)))
AND (cp.ClaimPaymentID IS NULL OR (CAST(cp.PaymentDate as date) >= CAST(b.StartDate as date) AND CAST(cp.PaymentDate as date) <= CAST(b.EndDate as date)))
group by b.MemberBenefitID,
b.MemberTypeID,
m.Value,
b.MedicalTypeID,
md.Value,
b.Period,
b.StartDate,
b.EndDate,
b.Allocated,
b.ClaimToDate,
b.NoOfDependents
order by b.Period desc
GO