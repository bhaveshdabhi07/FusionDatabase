SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_MEMBER_BENEFITS]
(@ClaimDate datetime = null,
@MemberID int)
AS

--DECLARE @ClaimDate datetime=NULL
--DECLARE @MemberID int=2120

Select Distinct
MB.MemberBenefitID,
MB.MemberTypeID,
m.Value as MemberType,
MB.MedicalTypeID,
md.Value as MedicalType,
MB.Period,
MB.StartDate,
MB.EndDate,
MB.Allocated,
SUM(ISNULL(SP.PaymentAmount,0)) as ClaimToDate,
MB.NoOfDependents
From MemberBenefits MB
join Lookup m on MB.MemberTypeID = m.LookupID
join Lookup md on MB.MedicalTypeID = md.LookupID
Left Join Practitioner P
ON MB.MedicalTypeID = P.MedicalTypeID
Left Join (select SPP.MemberID,SPP.PractitionerID,SPP.PaymentAmount from SBF_CLAIM_PAYMENT SPP Join SBF_CLAIM_MASTER SM ON SPP.ClaimID = SM.ClaimID where SM.Status = 'Claim Processed') SP
ON SP.MemberID = MB.MemberID AND SP.PractitionerID = P.PractitionerID

Where MB.MemberID = @MemberID
AND (@ClaimDate IS NULL OR (CAST(@ClaimDate as date) >= CAST(MB.StartDate as date) AND CAST(@ClaimDate as date) <= CAST(MB.EndDate as date)))
group by MB.MemberBenefitID,
MB.MemberTypeID,
m.Value,
MB.MedicalTypeID,
md.Value,
MB.Period,
MB.StartDate,
MB.EndDate,
MB.Allocated,
MB.ClaimToDate,
MB.NoOfDependents
order by MB.Period desc
GO