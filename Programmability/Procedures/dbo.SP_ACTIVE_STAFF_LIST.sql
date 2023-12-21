SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ACTIVE_STAFF_LIST](
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@Search AS Nvarchar(max)
)  
AS 
--Created by : MUBIN SAIYED
--Created date : 2020/12/21
--Modified by : 
--Last modified :
--Comments    : 

Select st.StaffID,st.FirstName + ' ' + st.Surname AS StaffName,
st.StaffPicture,st.StaffNum StaffNumber,ps.Value PositionName into #ActiveStaffs  
from Staff st 
left join Lookup ps on st.position=ps.LookupID
where isnull(st.isActive,'false') != 'false' 
and (isnull(@Search,'')='' 
or ISNULL(st.FirstName + ' ' + st.Surname,'') like '%'+ @Search + '%' 
or ISNULL(st.StaffNum,'') like '%'+ @Search + '%'
or ISNULL(ps.Value,'') like '%'+ @Search + '%')

Declare @Count int=0
select @Count=COUNT(StaffID) from #ActiveStaffs

select @Count AS 'RowCount',* from #ActiveStaffs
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
            THEN PositionName END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN PositionName END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
GO