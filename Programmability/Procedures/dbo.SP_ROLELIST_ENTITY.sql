SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_ROLELIST_ENTITY]
(
	@EntityIDs as Nvarchar(max)
)
AS
BEGIN
select distinct jr.EntityID,jsr.EntityJobRoleID,rl.Value+' ('+en.Company+')' JobRoleName from EntityJobRole jr
join EntityJobRoleShiftRate jsr on jr.EntityJobRoleID=jsr.EntityJobRoleID
join Entity en on jr.EntityID=en.EntityID
join Lookup rl on jr.JobRoleID=rl.LookupID
where CharIndex(',' + convert(varchar,en.EntityID) +',' ,  ',' + @EntityIDs + ',') > 0
END
GO