SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Skills_Pivot_Export]
@StaffIDs NVARCHAR(MAX)
AS

IF OBJECT_ID(N'tempdb..#Skill') IS NOT NULL  
BEGIN
DROP TABLE #Skill
END

CREATE TABLE #Skill
(
[Order] int,
StaffID int,
StaffNo varchar(max),
StaffName varchar(max),
Division varchar(100),
BusinessUnit varchar(100),
Province varchar(100),
SkillName varchar(max),
SkillType varchar(200),
SkillClass varchar(200),
[Days] int
)

Insert Into #Skill
Select
0,
S.StaffID,
ISNULL(S.StaffNum,'') as [StaffNo],
ISNULL(S.FirstName,'') + ' ' + ISNULL(S.Surname,'') as [StaffName],
ISNULL(DIV.Value,'') as [Division],
ISNULL(BUS.Value,'') as [BusinessUnit],
ISNULL(PROV.Value,S.location) as [Province],
KSTL1.Value as [SkillName],
KSTL2.Value as [SkillType],
KSTL2.Class as [SkillClass],
Sum(DATEDIFF(DAY, USK.FromDate, USK.ToDate)+1) Days
From Staff S
Left Join Lookup DIV
ON S.Departmentid = DIV.LookupID
Left Join Lookup BUS
ON S.JobDepartment = BUS.LookupID
left join Lookup PROV
on (CASE ISNUMERIC(S.location) WHEN 1 THEN Convert(int,S.location) ELSE 0 END) = PROV.LookupID
LEFT JOIN UserSkill USK
ON USK.StaffID = S.StaffID
LEFT JOIN Lookup KSTL1
ON USK.SkillTypeID = KSTL1.LookupID
LEFT JOIN Lookup KSTL2
ON KSTL1.TempID = KSTL2.LookupID
Where S.isActive = 1 AND S.FirstName IS NOT NULL
AND ISNULL(KSTL2.Value,'') != '' AND ISNULL(KSTL2.Class,'') != ''
AND CharIndex(',' + convert(varchar,S.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0
group by S.StaffID,S.StaffNum, S.FirstName,S.Surname,DIV.Value,BUS.Value,ISNULL(PROV.Value,S.location),KSTL1.TempID, USK.SkillTypeID,KSTL1.Value,KSTL2.Class,KSTL2.Value


UPDATE #Skill
Set SkillClass = 'Key Skill',[Order] = 3
where SkillClass = 'KeySkillType'

UPDATE #Skill
Set SkillClass = 'Business Skill',[Order] = 4
where SkillClass = 'VerticalBusiness'

UPDATE #Skill
Set SkillClass = 'Qualification',[Order] = 2
where SkillClass = 'QualificationType'

UPDATE #Skill
Set SkillClass = 'Certification',[Order] = 1
where SkillClass = 'CertificationType'

UPDATE #Skill
Set SkillClass = 'Internal Training',[Order] = 5
where SkillClass = 'InternalTraining'


select * from #Skill
GO