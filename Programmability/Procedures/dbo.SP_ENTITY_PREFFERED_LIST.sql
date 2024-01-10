SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ENTITY_PREFFERED_LIST](
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@EntityID AS INT
)  
AS 
--Created by : MUBIN SAIYED
--Created date : 2020/12/21
--Modified by : 
--Last modified :
--Comments    : 
Select es.EntityPreferredStaffID,es.StaffID,st.FirstName + ' ' + st.Surname AS StaffName,
st.StaffPicture,st.StaffNum StaffNumber,
STUFF((SELECT ', ' + CAST(Value AS VARCHAR(10)) [text()]
         FROM StaffJobRoleMapping jr
		 join Lookup rn on jr.JobRoleID=rn.LookupID 
         WHERE StaffID = st.StaffID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') JobRoles into #PreferredStaffs  
from EntityPreferredStaff es
left join Staff st on es.StaffID=st.StaffID
where es.EntityID=@EntityID

Declare @Count int=0
select @Count=COUNT(EntityPreferredStaffID) from #PreferredStaffs

select @Count AS 'RowCount',* from #PreferredStaffs
order by
CASE WHEN @SortBy = 0 AND @SortOrder = 'ASC'
            THEN StaffName END ASC,
      CASE WHEN @SortBy = 0 AND @SortOrder = 'DESC'
            THEN StaffName END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN StaffNumber END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN StaffNumber END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN JobRoles END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN JobRoles END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
GO