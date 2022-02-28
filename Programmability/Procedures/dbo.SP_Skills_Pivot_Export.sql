SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Skills_Pivot_Export]
AS

IF OBJECT_ID(N'tempdb..#Skill') IS NOT NULL  
BEGIN
	DROP TABLE #Skill
END

CREATE TABLE #Skill
(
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
	ISNULL(S.StaffNum,'') as [StaffNo],
	ISNULL(S.FirstName,'') + ' ' + ISNULL(S.Surname,'') as [StaffName],
	ISNULL(DIV.Value,'') as [Division],
	ISNULL(BUS.Value,'') as [BusinessUnit],
	ISNULL(PROV.Value,'') as [Province],
	ISNULL(US.Description,'') + '(' + Convert(varchar,ISNULL(US.DateDif,0)) + ' year(s))' as [Description],
	ST.Value as [SkillType],
	ST.Class as [SkillClass]
From Staff S
Left Join Lookup DIV
ON S.Departmentid = DIV.LookupID
Left Join Lookup BUS
ON S.JobDepartment = BUS.LookupID
Left Join Lookup PROV
ON S.location = PROV.LookupID
Left Join (Select StaffID, SkillTypeID, Description, DATEDIFF(year,FromDate, ToDate) as [DateDif] From UserSkill) US
ON S.StaffID = US.StaffID
Left Join Lookup SK
ON US.SkillTypeID = SK.LookupID
Left Join Lookup ST
ON SK.TempID = ST.LookupID
Where S.isActive = 1

UPDATE #Skill
Set SkillClass = REPLACE(SkillClass,'KeySkillType','Key Skill')

UPDATE #Skill
Set SkillClass = REPLACE(SkillClass,'VerticalBusiness','Business Skill')

UPDATE #Skill
Set SkillClass = REPLACE(SkillClass,'CertificationType','Qualification')


Update #Skill
Set SkillType = SkillClass + ' - ' + SkillType

DECLARE @cols as nvarchar(max)
DECLARE @colsMAX as nvarchar(max)
DECLARE @Query as nvarchar(max)


SET @cols = STUFF((Select ',' + QUOTENAME(SkillType) From #Skill Group By SkillType FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')
set @colsMAX = STUFF((Select ', ISNULL(MAX(' + QUOTENAME(SkillType) + '),'''') as ' + QUOTENAME(SkillType)  From #Skill Group By SkillType FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')


SET @Query = 'Select 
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
			Group By StaffNo, StaffName, Division, BusinessUnit, Province
			ORDER BY [StaffName] ASC'

execute(@Query)
GO