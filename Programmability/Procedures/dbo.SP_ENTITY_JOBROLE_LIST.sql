SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ENTITY_JOBROLE_LIST](
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@EntityID AS INT,
@Search as Nvarchar(max)
)  
AS 
--Created by : MUBIN SAIYED
--Created date : 2024/01/11
--Modified by : 
--Last modified :
--Comments    : 
Select distinct es.EntityJobRoleID,COUNT(es.EntityJobRoleShiftID) ShiftCount into #JobRoleShifts from EntityJobRoleShift es
join EntityJobRole er on es.EntityJobRoleID=er.EntityJobRoleID
where er.EntityID=@EntityID
group by es.EntityJobRoleID 

SELECT er.EntityJobRoleID,er.JobRoleID,rl.Value JobRole,isnull(js.ShiftCount,0) ShiftCount 
into #EntityJobRoles from EntityJobRole er
left join Lookup rl on er.JobRoleID=rl.LookupID
left join #JobRoleShifts js on er.EntityJobRoleID=js.EntityJobRoleID
where er.EntityID=@EntityID
and (ISNULL(@Search,'')='' or rl.Value like '%'+@Search+'%')

Declare @Count int=0
select @Count=COUNT(EntityJobRoleID) from #EntityJobRoles

select @Count AS 'RowCount',* from #EntityJobRoles
order by
CASE WHEN @SortBy = 0 AND @SortOrder = 'ASC'
            THEN JobRole END ASC,
      CASE WHEN @SortBy = 0 AND @SortOrder = 'DESC'
            THEN JobRole END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN ShiftCount END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN ShiftCount END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
GO