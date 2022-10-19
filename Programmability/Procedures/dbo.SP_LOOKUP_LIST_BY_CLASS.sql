SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_LOOKUP_LIST_BY_CLASS](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@Class as nvarchar(max),
@BasicData as nvarchar(max),
@DocumentGroup as nvarchar(max)
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2020/08/04
--Modified by : 
--Last modified :
--Comments    : 
Declare @Count int=0

select @Count=COUNT(lkp.LookupID) from Lookup lkp
where Class=@Class
AND (@BasicData IS NULL OR lkp.Value LIKE '%'+@BasicData+'%' OR lkp.info LIKE '%'+@BasicData+'%')
AND (@DocumentGroup IS NULL OR CharIndex(',' + convert(varchar,lkp.TempID) +',' ,  ',' + @DocumentGroup + ',') > 0)

select @Count AS 'RowCount',lkp.LookupID,lkp.Value Name,lkp.info Description,g.Value as GroupName,lkp.value2 as Module,isnull(lkp.IsRequired,'false') IsRequired,lkp.ExpiryType as TemplateID,
JSON_VALUE(
REPLACE(
	(Select _ = div.Value From DocTypeDivisionMapping mp Left Join Lookup div ON mp.DivisionID = div.LookupID Where mp.DocumentTypeID = lkp.LookupID FOR JSON PATH)
	,'"},{"_":"',', '),'$[0]._') as Division
from Lookup lkp
left join Lookup g on lkp.TempID = g.LookupID
where lkp.Class=@Class
AND (@BasicData IS NULL OR lkp.Value LIKE '%'+@BasicData+'%' OR lkp.info LIKE '%'+@BasicData+'%')
AND (@DocumentGroup IS NULL OR CharIndex(',' + convert(varchar,lkp.TempID) +',' ,  ',' + @DocumentGroup + ',') > 0)
order by lkp.Value
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO