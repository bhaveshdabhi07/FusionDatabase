SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ENTITY_JOBROLE_RATE](
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@EntityID AS INT = null,
@JobRoleID AS INT = null
)  
AS 
--Created by : MUBIN SAIYED
--Created date : 2024/01/12
--Modified by : BHAVESH DABHI
--Last modified : 2024/09/19
--Comments    : Added Date range with the Job role in the list
Select sr.EntityJobRoleShiftRateID,E.Company,rl.Value JobRole,st.Value ShiftType,ISNULL(sr.PayRate,0) as PayRate,ISNULL(sr.ChargeRate,0) as ChargeRate,
(CASE WHEN ejsr.ID IS NOT NULL THEN CONVERT(varchar,ejsr.DateFrom,103) + ' - ' + CONVERT(varchar,ejsr.DateTo,103) ELSE '' END) as DateRange into #EntityJobRoles
from EntityJobRole jr 
LEFT JOIN Entity E ON E.EntityID = jr.EntityID
left join EntityJobRoleShift jrs on jr.EntityJobRoleID = jrs.EntityJobRoleID
left join EntityJobRoleShiftRate sr on jr.EntityJobRoleID = sr.EntityJobRoleID AND jrs.ShiftTypeID = sr.ShiftTypeID
left join EntityJobRoleShiftRatesDateRange ejsr on sr.DateRangeID = ejsr.ID
left join Lookup st on jrs.ShiftTypeID=st.LookupID
left join Lookup rl on jr.JobRoleID=rl.LookupID
where (@EntityID IS NULL OR jr.EntityID=@EntityID) and (@JobRoleID is null or jr.JobRoleID=@JobRoleID)

Declare @Count int=0
select @Count=COUNT(EntityJobRoleShiftRateID) from #EntityJobRoles

IF(@EntityID IS NOT NULL)
BEGIN

select @Count AS 'RowCount',Company,EntityJobRoleShiftRateID,JobRole,ShiftType,DateRange,PayRate,ChargeRate from #EntityJobRoles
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
            THEN DateRange END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN DateRange END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN PayRate END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN PayRate END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN ChargeRate END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN ChargeRate END DESC,
      CASE WHEN @SortBy = 0 AND isnull(@SortOrder,'')=''
            THEN JobRole END ASC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
END
ELSE 
BEGIN
	select @Count AS 'RowCount',Company,EntityJobRoleShiftRateID,JobRole,ShiftType,PayRate,ChargeRate from #EntityJobRoles
	order by Company,JobRole,ShiftType asc
END
GO