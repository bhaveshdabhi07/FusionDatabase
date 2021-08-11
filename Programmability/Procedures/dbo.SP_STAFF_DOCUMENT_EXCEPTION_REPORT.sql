SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_STAFF_DOCUMENT_EXCEPTION_REPORT]
@Divisions nvarchar(max) = null,
@BusinessUnit nvarchar(max) = null,
@Staffs nvarchar(max) = null,
@DocumentTypes nvarchar(max) = null
AS

--------------------------------------------
--Created By    :	Bhavesh Dabhi
--Created Date  :	10/12/2020
--Modified by   :  
--Modified Date : 
--Comments		:	
--------------------------------------------

select
l.LookupID as DocumentTypeID,
l.Value as DocType,
s.StaffID,
s.Firstname +' '+s.Surname as StaffName,
s.StaffPicture,
dp.Value as Division,
b.Value as BusinessUnit,
p.Value as Position,
s.StaffNum
from Staff s
join Users u on s.StaffID = u.StaffID
join (select * from Lookup where Class = 'StaffDocType') l on 1 = 1
left join Lookup dp on s.Departmentid = dp.LookupID
left join Lookup b on s.JobDepartment = b.LookupID
left join Lookup p on s.position = p.LookupID
where ISNULL(s.isActive,0) = 1 AND l.LookupID NOT IN
(
select DISTINCT cd.DocumentTypeId from CommonDocument cd where cd.CommonId = s.StaffID AND cd.CommonType = 'Staff'
)

AND (@Divisions IS NULL OR (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @Divisions + ',') > 0))
AND (@BusinessUnit IS NULL OR (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0))
AND (@Staffs IS NULL OR (CharIndex(',' + convert(varchar, s.StaffID) +',' ,  ',' + @Staffs + ',') > 0))
AND (@DocumentTypes IS NULL OR (CharIndex(',' + convert(varchar, l.LookupID) +',' ,  ',' + @DocumentTypes + ',') > 0))
GO