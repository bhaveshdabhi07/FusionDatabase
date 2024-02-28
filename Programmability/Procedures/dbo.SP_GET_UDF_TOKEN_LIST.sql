SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_UDF_TOKEN_LIST]
(
@Start int,
@Length int,
@SortColumn int,
@SortDir varchar(50),
@FormName as varchar(100),
@EnableWebForms as BIT = 0,
@GroupID as int = null,
@SubGroupID as int = null,
@FieldName as varchar(100) = null
)
AS

if @Length = -1 Set @Length = 9223372036854775807 

 IF OBJECT_ID(N'tempdb..#UDFTokenList', 'U') IS NOT NULL BEGIN DROP TABLE #UDFTokenList END
CREATE TABLE #UDFTokenList
(
	ID int Identity(1,1),
	CustomFieldID int,
	GroupID int,
	SubGroupID int,
	Fieldname varchar(500),
	GroupName varchar(500),
	SubGroupName varchar(500),
	[Order] int
)

insert into #UDFTokenList
select
	cf.CustomFieldID,
	l.LookupID as GroupID,
	ll.LinkLookupID as SubGroupID,
	cf.Fieldname,
	l.Value as GroupName,
	ll.Value as SubGroupName,
	cf.[Order]
	from Lookup l
	join LinkLookup ll
	on l.LookupID = ll.LinkedTo
	and ll.Class = 'udfsubgroup'
	join CustomFields cf
	on cf.GroupID = l.LookupID
	and cf.SubGroupID = ll.LinkLookupID
	join CustomFieldForms ff
	on ff.formID = cf.FormName
	where
	l.Class = 'udgroups'
	and ff.formName = @FormName
	AND ((@EnableWebForms = 1 AND ISNULL(l.OrAlternative,0) = 1)
	OR (@EnableWebForms = 0 AND ISNULL(l.OrAlternative,0) = 0))
	AND (@GroupID IS NULL OR l.LookupID = @GroupID)
	AND (@SubGroupID IS NULL OR ll.LinkLookupID = @SubGroupID)
	AND (@FieldName IS NULL OR cf.Fieldname LIKE '%'+@FieldName+'%')


select * from #UDFTokenList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir is null
THEN GroupName END,
CASE WHEN @SortColumn = 0 AND @SortDir = 'asc'
THEN GroupName END ASC,
  CASE WHEN @SortColumn = 0 AND @SortDir = 'desc'
THEN GroupName END DESC,
CASE WHEN @SortColumn = 1 AND @SortDir = 'asc'
THEN SubGroupName END ASC,
  CASE WHEN @SortColumn = 1 AND @SortDir = 'desc'
THEN SubGroupName END DESC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'asc'
THEN Fieldname END ASC,
  CASE WHEN @SortColumn = 2 AND @SortDir = 'desc'
THEN Fieldname END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #UDFTokenList
GO