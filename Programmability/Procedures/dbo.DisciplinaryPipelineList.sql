SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[DisciplinaryPipelineList]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@Name as Nvarchar(max),
@StatusID int = null,
@DisciplinaryTypeIDs as Nvarchar(max)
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
CASE WHEN @Order = 0 THEN X.StaffDisciplinaryID END desc,
CASE WHEN @Order = 1 AND @Column = 'Name' THEN X.Name END,
CASE WHEN @Order = 2 AND @Column = 'Name' THEN X.Name END desc,
CASE WHEN @Order = 1 AND @Column = 'EmployeeNumber' THEN X.EmployeeNumber END,
CASE WHEN @Order = 2 AND @Column = 'EmployeeNumber' THEN X.EmployeeNumber END desc,
CASE WHEN @Order = 1 AND @Column = 'Department' THEN X.Department END,
CASE WHEN @Order = 2 AND @Column = 'Department' THEN X.Department END desc,
CASE WHEN @Order = 1 AND @Column = 'CaseName' THEN X.CaseName END,
CASE WHEN @Order = 2 AND @Column = 'CaseName' THEN X.CaseName END desc,
CASE WHEN @Order = 1 AND @Column = 'CompanyName' THEN X.RequesterName END,
CASE WHEN @Order = 2 AND @Column = 'CompanyName' THEN X.RequesterName END desc,
CASE WHEN @Order = 1 AND @Column = 'RequesterName' THEN X.RequesterName END,
CASE WHEN @Order = 2 AND @Column = 'RequesterName' THEN X.RequesterName END desc,
CASE WHEN @Order = 1 AND @Column = 'ContactNumber' THEN X.RequesterName END,
CASE WHEN @Order = 2 AND @Column = 'ContactNumber' THEN X.RequesterName END desc,
CASE WHEN @Order = 1 AND @Column = 'InvestigatedBy' THEN X.InvestigatedBy END,
CASE WHEN @Order = 2 AND @Column = 'InvestigatedBy' THEN X.InvestigatedBy END desc,
CASE WHEN @Order = 1 AND @Column = 'DisciplinaryType' THEN X.DisciplinaryType END,
CASE WHEN @Order = 2 AND @Column = 'DisciplinaryType' THEN X.DisciplinaryType END desc
) AS [Key],*
FROM 
(
select 
sd.StaffDisciplinaryID,
st.Value Status,
sd.DisciplinaryStatusID as StatusID,
isnull(s.Firstname,'')+' '+isnull(s.Surname,'') Name,
distyp.Value DisciplinaryType,
distyp.Colour as DisciplinaryTypeColor,
d.Value as Department,
sd.CaseName,
s.Cell as MobileNo,
s.Email as EmailAddress,
s.StaffNum as EmployeeNumber,
s.StaffPicture as StaffPic,
sd.CompanyName,
sd.RequesterName,
sd.ContactNumber,
isnull(inv.Firstname,'')+' '+isnull(inv.Surname,'') InvestigatedBy,
inv.StaffPicture InvestigatedByPic
	from StaffDisciplinary sd 
	left join Staff s
	on s.StaffID=sd.StaffID 
	left join (select LookupID,Value from Lookup where Class='DisciplinaryStatus') st
	on sd.DisciplinaryStatusID=st.LookupID 
	left join (select LookupID,Value,Colour from Lookup where Class='DisciplinaryType') distyp
	on sd.DisciplinaryTypeID=distyp.LookupID 
	left join Staff inv
	on sd.InvestigatedBy=inv.StaffID
	left join Lookup d
	on s.JobDepartment=d.LookupID
	where sd.DisciplinaryStatusID=@StatusID 
	and (@Name IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @Name + '%')
	and (@DisciplinaryTypeIDs is null or @DisciplinaryTypeIDs = '' OR CharIndex(',' + convert(varchar,sd.DisciplinaryTypeID) +',' ,  ',' + @DisciplinaryTypeIDs + ',') > 0)
	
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