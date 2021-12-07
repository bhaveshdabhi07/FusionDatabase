SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[ProcessBoardList]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@Name as Nvarchar(max),
@StatusID int = null
)
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     01/06/2021
Last modified by  :     
Last modified     :     
Comments		  :		
***************************************************************************/
SET ARITHABORT ON
BEGIN
select outtbl.* into #tmptbl
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @Order = 0 THEN X.StaffID END desc,
CASE WHEN @Order = 1 AND @Column = 'Name' THEN X.Name END,
CASE WHEN @Order = 2 AND @Column = 'Name' THEN X.Name END desc,
CASE WHEN @Order = 1 AND @Column = 'StaffNumber' THEN X.StaffNumber END,
CASE WHEN @Order = 2 AND @Column = 'StaffNumber' THEN X.StaffNumber END desc,
CASE WHEN @Order = 1 AND @Column = 'JobDepartment' THEN X.JobDepartment END,
CASE WHEN @Order = 2 AND @Column = 'JobDepartment' THEN X.JobDepartment END desc,
CASE WHEN @Order = 1 AND @Column = 'Division' THEN X.Division END,
CASE WHEN @Order = 2 AND @Column = 'Division' THEN X.Division END desc,
CASE WHEN @Order = 1 AND @Column = 'Position' THEN X.Position END,
CASE WHEN @Order = 2 AND @Column = 'Position' THEN X.Position END desc,
CASE WHEN @Order = 1 AND @Column = 'MobileNo' THEN X.MobileNo END,
CASE WHEN @Order = 2 AND @Column = 'MobileNo' THEN X.MobileNo END desc,
CASE WHEN @Order = 1 AND @Column = 'Email' THEN X.Email END,
CASE WHEN @Order = 2 AND @Column = 'Email' THEN X.Email END desc
) AS [Key],*
FROM 
(
select 
s.StaffID,
st.Value Status,
s.ProcessStatusID as StatusID,
isnull(s.Firstname,'')+' '+isnull(s.Surname,'') Name,
d.Value as JobDepartment,
div.Value as Division,
p.Value as Position,
s.Cell as MobileNo,
s.Email as Email,
s.StaffNum as StaffNumber,
s.StaffPicture as StaffPic
	from Staff s
	left join (select LookupID,Value from Lookup where Class='ProcessStatus') st
	on s.ProcessStatusID=st.LookupID 
	left join Lookup d
	on s.JobDepartment=d.LookupID
	left join Lookup div
	on s.Departmentid=div.LookupID
	left join Lookup p
	on s.position=p.LookupID
	where s.ProcessStatusID=@StatusID 
	and (@Name IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @Name + '%')
	
)X
) outtbl


SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@end + @Start) OR @end = -1)

If (OBJECT_ID('tempdb..#tmptbl') Is Not Null)
Begin
Drop Table #tmptbl
End

END

SET ARITHABORT OFF
GO