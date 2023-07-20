SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_MERGE_CONTACTS]
@EntityContactIDToRemain int,
@EntityIDContactToRemove nvarchar(max)
AS

IF OBJECT_ID('tempdb..#ContactFieldList') IS NOT NULL
DROP TABLE #ContactFieldList

CREATE TABLE #ContactFieldList
(
    ID int Identity(1,1) NOT NULL,
    TableName varchar(max),
    FieldName varchar(max)
)

Insert Into #ContactFieldList (TableName, FieldName)
SELECT 
o.name as [TableName],
c.name as [FieldName] 
FROM Syscolumns c 
left join sysobjects o 
on c.id = o.id 
INNER JOIN  
    sys.types ty ON c.xusertype = ty.user_type_id
where c.xtype = 56
and o.name <> 'EntityContact' 
and o.name <> 'CustomFieldValues'
AND o.name not like 'vw%' 
AND (c.name like 'EntityContactID' OR c.name like 'ContactID' OR c.name like 'AttentionOf'  )
and o.xtype NOT IN ('V','TF','TT') 
and ty.name = 'int'
and c.colstat = 0


DECLARE @TableName VARCHAR(1000)
DECLARE @FieldName VARCHAR(1000)
DECLARE @DymamicSQL varchar(max)
DECLARE @Min int = (Select MIN(ID) From #ContactFieldList)
DECLARE @Max int = (Select MAX(ID) from #ContactFieldList)
 

WHILE (@Max >= @Min)
BEGIN
SET @TableName = (Select TableName From #ContactFieldList Where ID = @Min)
SET @FieldName = (Select FieldName From #ContactFieldList Where ID = @Min)
SET @DymamicSQL = 'Update ' + @TableName + '
	SET ' + @FieldName + '  = ' + CONVERT(varchar,@EntityContactIDToRemain) + '
    WHERE CharIndex('','' + convert(varchar,'+@FieldName+') +'','' ,  '','+ @EntityIDContactToRemove+ ','') > 0'

exec (@DymamicSQL)

SET @Min = (Select Min(ID) From #ContactFieldList Where ID > @Min)
END

Declare @CustomFieldIDs Table  
(  
  CustomFieldID int  
)  

insert into @CustomFieldIDs
select DISTINCT CustomFieldID from CustomFieldValues where EntityID = @EntityContactIDToRemain AND CapturedType = 2

update CustomFieldValues
set EntityID = @EntityContactIDToRemain
where CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDContactToRemove + ',') > 0 AND CapturedType = 2
AND CustomFieldID NOT IN (select CustomFieldID from @CustomFieldIDs)

delete from CustomFieldValues
where  CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDContactToRemove + ',') > 0
AND CustomFieldID IN (select CustomFieldID from @CustomFieldIDs)

Delete From EntityContact Where CharIndex(',' + convert(varchar,EntityContactID) +',' ,  ',' + @EntityIDContactToRemove + ',') > 0
GO