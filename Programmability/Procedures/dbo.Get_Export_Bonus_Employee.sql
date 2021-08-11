SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[Get_Export_Bonus_Employee]
@SelectedIds nvarchar(max)
as

select 
s.StaffID,
ISNULL(D.Value,'') as Division,
ISNULL(B.Value,'') as BusinessUnit,
s.Firstname as FirstName,
s.Surname as SurName,
ISNULL(OC.Value,'') as OccuCat,
ISNULL(OL.Value,'') as OccuLevel,
ISNULL(s.StaffNum,'') as StaffNo,
ISNULL(s.IDNum,'') as IDNumber,
ISNULL(P.Value,'') as Position,
ISNULL(RC.Value,'') as ReportCategory,
s.TaxOffice,
s.DateEmployed as DateEmp,
s.TerminationDate,
pb.BonusId,
pb.TFCEAmount,
pb.TFCEDate,
pb.FinComp,
pb.IndComp,
pb.ProRataPerc,
pb.ProRataAmount,
pb.CalculatedAmount,
pb.AdjustmentAmount,
pb.GlobalAdjustmentPerc,
pb.IncentiveBonusAmount,
pb.IncentiveBonusPerc,
pb.GrossTotalAmount,
pb.PFDeductionAmount,
pb.FinalNetBonusAmount,
pb.IsApproved,
pb.ApprovedByUserID,
ISNULL(u.FirstName,'') as UserFirstName,
ISNULL(u.Surname,'') as UserSurName,
pb.DateApproved,
pb.DateCaptured,
pb.Comment,
ISNULL(c.Value,'') as FullComment,
ISNULL(ps.Score,0) as Score,
ISNULL(ps.IndividualName,'') as IndividualName
from Staff s 
left join Lookup D on s.Departmentid = D.LookupID
left join Lookup B on s.JobDepartment = B.LookupID
left join Lookup P on s.position = P.LookupID
left join Lookup OC on s.OccCat = OC.LookupID
left join Lookup OL on s.OccLevel = OL.LookupID
left join Lookup RC on s.ProjectReportCategoryID = RC.LookupID
left join (select * from PerformanceBonuses where IsApproved = 1 OR IsApproved is null) pb on s.StaffID = pb.StaffID
left join Users u on pb.ApprovedByUserID = u.UserID
left join Lookup c on pb.Comment = c.LookupID
left join (select pcn.Name as IndividualName,pis.Score,pis.BonusID from PerformanceBonusIndScores pis join PerformanceMgmtContractNav pcn on pis.PerformanceSectionID = pcn.ID) ps on pb.BonusId = ps.BonusID
where  CharIndex(',' + convert(varchar, s.StaffID) +',' ,  ',' + @SelectedIds + ',') > 0
GO