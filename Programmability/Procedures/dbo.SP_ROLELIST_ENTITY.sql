SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_ROLELIST_ENTITY]
(
	@EntityIDs as Nvarchar(max)
)
AS
--Created by : MUBIN SAIYED
--Created date : 2020/12/26
--Modified by : BHAVESH DABHI
--Last modified : 2024/09/19
--Comments    : Added Dateranges with the job role name
BEGIN
select distinct jr.EntityID,jsr.EntityJobRoleID,jsr.DateRangeID,rl.Value+' ('+en.Company+') ' 
+ (CASE WHEN ejsr.ID IS NOT NULL THEN CONVERT(varchar,ejsr.DateFrom,103) + ' - ' + CONVERT(varchar,ejsr.DateTo,103) ELSE '' END) JobRoleName from EntityJobRole jr
join EntityJobRoleShiftRate jsr on jr.EntityJobRoleID=jsr.EntityJobRoleID
join Entity en on jr.EntityID=en.EntityID
join Lookup rl on jr.JobRoleID=rl.LookupID
left join EntityJobRoleShiftRatesDateRange ejsr on jsr.DateRangeID = ejsr.ID
where CharIndex(',' + convert(varchar,en.EntityID) +',' ,  ',' + @EntityIDs + ',') > 0
END
GO