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
	StaffID int,
	StaffNo varchar(max),
	StaffName varchar(max),
	Division varchar(100),
	BusinessUnit varchar(100),
	Province varchar(100),
	[Description] varchar(max),
	SkillType varchar(200),
	SkillClass varchar(200)
)

Insert Into #Skill
Select
	S.StaffID,
	ISNULL(S.StaffNum,'') as [StaffNo],
	ISNULL(S.FirstName,'') + ' ' + ISNULL(S.Surname,'') as [StaffName],
	ISNULL(DIV.Value,'') as [Division],
	ISNULL(BUS.Value,'') as [BusinessUnit],
	ISNULL(PROV.Value,'') as [Province],
	CASE WHEN USK.Description IS NULL THEN NULL ELSE 
	(ISNULL(USK.Description,'') + 
	(CASE WHEN ISNULL(USK.Years,0) > 0 OR ISNULL(USK.Months,0) > 0 OR ISNULL(USK.Days,0) > 0 THEN 
	'(' + 
	(CASE WHEN ISNULL(USK.Years,0) > 0 THEN Convert(varchar,ISNULL(USK.Years,0)) + (CASE WHEN ISNULL(USK.Years,0) > 1 THEN ' years, ' ELSE ' year, ' END) ELSE '' END) + 
	(CASE WHEN ISNULL(USK.Months,0) > 0 THEN Convert(varchar,ISNULL(USK.Months,0)) + (CASE WHEN ISNULL(USK.Months,0) > 1 THEN ' months, ' ELSE ' month, ' END) ELSE '' END) + 
	(CASE WHEN ISNULL(USK.Days,0) > 0 THEN Convert(varchar,ISNULL(USK.Days,0)) + (CASE WHEN ISNULL(USK.Days,0) > 1 THEN ' days' ELSE ' day' END) ELSE '' END) + 
	')' ELSE '' END))
	END as [Description],
	KSTL2.Value as [SkillType],
	KSTL2.Class as [SkillClass]
From Staff S
Left Join Lookup DIV
ON S.Departmentid = DIV.LookupID
Left Join Lookup BUS
ON S.JobDepartment = BUS.LookupID
Left Join Lookup PROV
ON S.location = PROV.LookupID
LEFT JOIN (Select StaffID, SkillTypeID, Description, 
DATEDIFF(yy, FromDate, ToDate) as [Years],
ABS(DATEDIFF(mm, DATEADD(yy, DATEDIFF(yy, FromDate, ToDate), FromDate), ToDate)) as [Months],
ABS(DATEDIFF(dd, DATEADD(mm, DATEDIFF(mm, DATEADD(yy, DATEDIFF(yy, FromDate, ToDate), FromDate), ToDate), DATEADD(yy, DATEDIFF(yy, FromDate, ToDate), FromDate)), ToDate)) as [Days] From UserSkill) USK
	ON USK.StaffID = S.StaffID 
LEFT JOIN Lookup KSTL1
	ON USK.SkillTypeID = KSTL1.LookupID
LEFT JOIN Lookup KSTL2
	ON KSTL1.TempID = KSTL2.LookupID 
Where S.isActive = 1 AND S.FirstName IS NOT NULL
AND ISNULL(KSTL1.Value,'') != '' AND ISNULL(USK.Description,'') != ''
AND CharIndex(',' + convert(varchar,S.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0


UPDATE #Skill
Set SkillClass = REPLACE(SkillClass,'KeySkillType','Key Skill')

UPDATE #Skill
Set SkillClass = REPLACE(SkillClass,'VerticalBusiness','Business Skill')

UPDATE #Skill
Set SkillClass = REPLACE(SkillClass,'CertificationType','Qualification')


Update #Skill
Set SkillType = SkillClass + ' ~ ' + SkillType

DECLARE @cols as nvarchar(max)
DECLARE @colsMAX as nvarchar(max)
DECLARE @Query as nvarchar(max)


SET @cols = STUFF((Select ',' + QUOTENAME(SkillType) From #Skill Group By SkillType FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')
set @colsMAX = STUFF((Select ', ISNULL(MAX(' + QUOTENAME(SkillType) + '),'''') as ' + QUOTENAME(SkillType)  From #Skill Group By SkillType FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')


SET @Query = 'Select 
				StaffID,
				StaffNo,
				StaffName,
				Division,
				BusinessUnit,
				Province,'
				+ @colsMAX + '

			From (
			Select 
				*
			From #Skill ) as X
			Pivot(
			MAX([Description])
			FOR [SkillType] IN (' + @cols + ')
			) as P
			Group By StaffID, StaffNo, StaffName, Division, BusinessUnit, Province
			ORDER BY [StaffName] ASC'

execute(@Query)
GO