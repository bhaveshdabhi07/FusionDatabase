SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SBF_CARDS_REPORT]
(@MemberIDs NVARCHAR(MAX))
AS
Declare @cols as varchar(1000),
@sumcols as varchar(1000),
@query  AS NVARCHAR(MAX);
SET @cols= (STUFF((SELECT distinct ',' + '['+ CAST(l.Value AS VARCHAR(max))+']' FROM Lookup l where Class = 'MedicalTypes'
            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,''))

SET @sumcols= (STUFF((SELECT distinct ',' + 'SUM(['+ CAST(l.Value AS VARCHAR(max))+']) AS [' + CAST(l.Value AS VARCHAR(max)) + ']' FROM Lookup l where Class = 'MedicalTypes'
            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,''))

set @query = 'SELECT 
			A.MemberID,
			A.MemberNo,
			A.FirstName,
			A.Surname,
			A.Initials,
			A.IDNumber,
			A.BirthDate,
			A.DateJoined,
			A.MCardFirstTimeIssued,
			A.DateOfMCardFirstTimeIssued,
			A.MCardReIssued,
			A.DateOfMCardReIssued,
			A.EmployerNumber,
			A.EmployerName,
			A.ClaimDate,
			A.DependentID,
			A.DependentName,
			A.Relation,
			A.DependentBirthDate,
			A.SalesConsultant,
			'+@sumcols+ '
			FROM (
					Select Distinct
					m.MemberID,
					m.MemberNo,
					ec.FirstName,
					ec.Surname,
					ec.Initials,
					ec.IDNumber,
					ec.BirthDate,
					m.DateJoined,
					m.NoOfDependents,
					m.MCardFirstTimeIssued,
					m.DateOfMCardFirstTimeIssued,
					m.MCardReIssued,
					m.DateOfMCardReIssued,
					m.EmployerNumber,
					m.EmployerName,
					m.ClaimDate,
					mdp.DependentID,
					mdp.FirstName + '' '' + mdp.Surname as DependentName,
					mdp.Relation,
					mdp.BirthDate as DependentBirthDate,
					MBB.MedicalType,
					MBB.Allocated - MBB.ClaimToDate as benefits,
					e.SalesCons SalesConsultant
					From Member m
					Left Join EntityContact ec
					ON m.EntityContactID = ec.EntityContactID
					Left Join V_OnlineCompaniesListView e
					ON ec.EntityID = e.EntityID
					left join MemberDependent mdp 
					ON m.MemberID = mdp.MemberID
					left join 
						(select Distinct
						MB.MemberBenefitID,
						MB.MemberID,
						MB.MedicalTypeID,
						md.Value as MedicalType,
						MB.Allocated,
						SUM(ISNULL(SP.PaymentAmount,0)) as ClaimToDate
						from MemberBenefits MB
						left join Lookup md on MB.MedicalTypeID = md.LookupID
						Left Join Practitioner P
						ON MB.MedicalTypeID = P.MedicalTypeID
						Left Join SBF_CLAIM_PAYMENT SP
						ON SP.MemberID = MB.MemberID AND SP.PractitionerID = P.PractitionerID
						AND (CAST(SP.PaymentDate as date) >= CAST(MB.StartDate as date) AND CAST(SP.PaymentDate as date) <= CAST(MB.EndDate as date))
						Where (CAST(GetDate() as date) >= CAST(MB.StartDate as date) AND CAST(GetDate() as date) <= CAST(MB.EndDate as date))
						group by MB.MemberBenefitID,
						MB.MemberID,
						MB.MedicalTypeID,
						md.Value,
						MB.Allocated,
						MB.ClaimToDate
						)MBB on m.MemberID = MBB.MemberID
						where CharIndex('','' + convert(varchar,m.MemberID) +'','' ,  '',' + @MemberIDs + ','') > 0
			)AA
			PIVOT(SUM(benefits) FOR MedicalType IN ('+@cols+ ')) as A 
			GROUP BY MemberID,
			MemberNo,
			FirstName,
			Surname,
			Initials,
			IDNumber,
			BirthDate,
			DateJoined,
			MCardFirstTimeIssued,
			DateOfMCardFirstTimeIssued,
			MCardReIssued,
			DateOfMCardReIssued,
			EmployerNumber,
			EmployerName,
			ClaimDate,
			DependentID,
			DependentName,
			Relation,
			DependentBirthDate,
			SalesConsultant
			order by MemberNo'

execute(@query)
GO