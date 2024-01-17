SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ENTITY_JOBROLE_RATE](
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@EntityID AS INT,
@JobRoleID AS INT
)  
AS 
--Created by : MUBIN SAIYED
--Created date : 2024/01/12
--Modified by : 
--Last modified :
--Comments    : 
Select sr.EntityJobRoleShiftRateID,rl.Value JobRole,st.Value ShiftType,sr.PayRate,sr.ChargeRate into #EntityJobRoles
from EntityJobRoleShiftRate sr 
join EntityJobRole jr on sr.EntityJobRoleID=jr.EntityJobRoleID
left join Lookup st on sr.ShiftTypeID=st.LookupID
left join Lookup rl on jr.JobRoleID=rl.LookupID
where jr.EntityID=@EntityID and (@JobRoleID is null or jr.JobRoleID=@JobRoleID)

Declare @Count int=0
select @Count=COUNT(EntityJobRoleShiftRateID) from #EntityJobRoles

select @Count AS 'RowCount',EntityJobRoleShiftRateID,JobRole,ShiftType,PayRate,ChargeRate from #EntityJobRoles
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN JobRole END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN JobRole END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN ShiftType END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN ShiftType END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN PayRate END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN PayRate END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN ChargeRate END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN ChargeRate END DESC,
      CASE WHEN @SortBy = 0 AND isnull(@SortOrder,'')=''
            THEN JobRole END ASC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
GO