SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ACTIVE_STAFF_LIST](
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@Search AS Nvarchar(max),
@EntityID AS INT
)  
AS 
--Created by : MUBIN SAIYED
--Created date : 2020/12/21
--Modified by : 
--Last modified :
--Comments    : 

select JobRoleID into #EntityRoleIDs from EntityJobRole where EntityID=@EntityID

select distinct StaffID into #EntityRoleStaffIDs from StaffJobRoleMapping sm
join #EntityRoleIDs er on sm.JobRoleID=er.JobRoleID

Select st.StaffID,st.FirstName + ' ' + st.Surname AS StaffName,
st.StaffPicture,st.StaffNum StaffNumber,
STUFF((SELECT ', ' + CAST(Value AS VARCHAR(10)) [text()]
         FROM StaffJobRoleMapping jr
		 join Lookup rn on jr.JobRoleID=rn.LookupID 
         WHERE StaffID = st.StaffID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') JobRoles into #ActiveStaffs  
from Staff st 
join #EntityRoleStaffIDs er on st.StaffID=er.StaffID
where isnull(st.isActive,'false') != 'false' 

Declare @Count int=0
select @Count=COUNT(StaffID) from #ActiveStaffs
where (isnull(@Search,'')='' 
or ISNULL(StaffName,'') like '%'+ @Search + '%' 
or ISNULL(StaffNumber,'') like '%'+ @Search + '%')
or ISNULL(JobRoles,'') like '%'+ @Search + '%'

select @Count AS 'RowCount',* from #ActiveStaffs
where (isnull(@Search,'')='' 
or ISNULL(StaffName,'') like '%'+ @Search + '%' 
or ISNULL(StaffNumber,'') like '%'+ @Search + '%')
or ISNULL(JobRoles,'') like '%'+ @Search + '%'
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN StaffName END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN StaffName END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN StaffNumber END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN StaffNumber END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN JobRoles END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN JobRoles END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
GO