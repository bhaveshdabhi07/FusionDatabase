SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE PROCEDURE [dbo].[GET_COMPANY_CONTACTS] (@DivisionArray varchar(1000), @SearchTerm varchar(50),@IsAdmin bit,@SalesConsultant int)
as


IF(@IsAdmin = 1)
BEGIN
select 
e.EntityID as ID,
e.Company+ 
(CASE
WHEN E.accountnum is not null 
then' ['+e.accountnum+']'
else '' end)+
(CASE
WHEN ll.Value is not null 
then' ['+ll.Value+']'
else '' end) as [Name],
'COMPANIES' as Category,
null as ParentID,
ll.Value as Type,
STUFF((SELECT ', ' + cast(l.Value as varchar(200))
FROM EntityDivision ed
join Lookup l on ed.DivisionID = l.LookupID
where ed.EntityID = e.EntityID 
FOR XML PATH ('')), 1, 1, '') as Divisions
from Entity e
left join Lookup ll on e.EntityTypeID = ll.LookupID
where 
e.Company is not null and e.Company LIKE '%'+@SearchTerm+'%' OR
e.accountnum is not null and e.accountnum LIKE '%'+@SearchTerm+'%'OR
ll.Value is not null and ll.Value LIKE '%'+@SearchTerm+'%'
group by e.EntityID,e.Company,ll.Value,e.accountnum

UNION ALL

select 
ec.EntityContactID as ID,
ec.FirstName +' '+ec.Surname as [Name],
'Contact' as Category,
ec.EntityID as ParentID,
null as [Type],
STUFF((SELECT ', ' + cast(l.Value as varchar(200))
FROM EntityContactDivision ed
join Lookup l on ed.DivisionID = l.LookupID
where ed.EntityContactID = ec.EntityContactID
FOR XML PATH ('')), 1, 1, '') as Divisions
from EntityContact ec
where ec.FirstName is not null and ec.Surname is not null and (ec.FirstName LIKE '%'+@SearchTerm+'%' OR ec.Surname LIKE '%'+@SearchTerm+'%')

group by ec.EntityContactID,ec.FirstName,ec.Surname,ec.EntityID

END
ELSE
BEGIN
select 
e.EntityID as ID,
e.Company+ 
(CASE
WHEN E.accountnum is not null 
then' ['+e.accountnum+']'
else '' end)+
(CASE
WHEN ll.Value is not null 
then' ['+ll.Value+']'
else '' end) as [Name],
'COMPANIES' as Category,
null as ParentID,
ll.Value as Type,
STUFF((SELECT ', ' + cast(l.Value as varchar(200))
FROM EntityDivision ed
join Lookup l on ed.DivisionID = l.LookupID
where ed.EntityID = e.EntityID
FOR XML PATH ('')), 1, 1, '') as Divisions
from Entity e
join EntityDivision edd on e.EntityID = edd.EntityID
left join Lookup ll on e.EntityTypeID = ll.LookupID
where 
(CharIndex(',' + convert(varchar, edd.DivisionID) +',' ,  ',' + @DivisionArray + ',') > 0)
and
(e.Company is not null and e.Company LIKE '%'+@SearchTerm+'%' OR
e.accountnum is not null and e.accountnum LIKE '%'+@SearchTerm+'%'OR
ll.Value is not null and ll.Value LIKE '%'+@SearchTerm+'%')
AND (@SalesConsultant IS NULL OR e.SalesConsID = @SalesConsultant)
group by e.EntityID,e.Company,ll.Value,e.accountnum

UNION ALL

select 
ec.EntityContactID as ID,
ec.FirstName +' '+ec.Surname as [Name],
'Contact' as Category,
ec.EntityID as ParentID,
null as [Type],
STUFF((SELECT ', ' + cast(l.Value as varchar(200))
FROM EntityContactDivision ed
join Lookup l on ed.DivisionID = l.LookupID
where ed.EntityContactID = ec.EntityContactID and (@DivisionArray IS NULL OR  CharIndex(',' + convert(varchar, ed.DivisionID) +',' ,  ',' + @DivisionArray + ',') > 0)
FOR XML PATH ('')), 1, 1, '') as Divisions
from EntityContact ec
join EntityContactDivision ecdd on ec.EntityContactID = ecdd.EntityContactID
where (CharIndex(',' + convert(varchar, ecdd.DivisionID) +',' ,  ',' + @DivisionArray + ',') > 0) and (ec.FirstName is not null and ec.Surname is not null and (ec.FirstName LIKE '%'+@SearchTerm+'%' OR ec.Surname LIKE '%'+@SearchTerm+'%'))
AND (@SalesConsultant IS NULL OR ec.SalesConsID = @SalesConsultant)
group by ec.EntityContactID,ec.FirstName,ec.Surname,ec.EntityID
END
GO