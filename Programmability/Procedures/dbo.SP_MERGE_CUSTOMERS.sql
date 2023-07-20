SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_MERGE_CUSTOMERS]
@EntityIDToRemain int,
@EntityIDToRemove nvarchar(max)
AS

IF OBJECT_ID('tempdb..#FieldList') IS NOT NULL
DROP TABLE #FieldList

CREATE TABLE #FieldList
(
    ID int Identity(1,1) NOT NULL,
    TableName varchar(max),
    FieldName varchar(max)
)

Insert Into #FieldList (TableName, FieldName)
SELECT 
o.name as [TableName],
c.name as [FieldName] 
FROM Syscolumns c 
left join sysobjects o 
on c.id = o.id 
INNER JOIN  
    sys.types ty ON c.xusertype = ty.user_type_id
where c.xtype = 56
and o.name <> 'Entity'
and o.name <> 'CustomFieldValues'
AND o.name not like 'vw%' 
AND (c.name like 'EntityID' OR c.name like 'SupplierID' OR c.name like 'ClientID' OR c.name like 'CompanyID'  )
and o.xtype NOT IN ('V','TF','TT') 
and ty.name = 'int'
and c.colstat = 0

DECLARE @TableName VARCHAR(1000)
DECLARE @FieldName VARCHAR(1000)
DECLARE @DymamicSQL varchar(max)
DECLARE @Min int = (Select MIN(ID) From #FieldList)
DECLARE @Max int = (Select MAX(ID) from #FieldList)
 

WHILE (@Max >= @Min)
BEGIN
SET @TableName = (Select TableName From #FieldList Where ID = @Min)
SET @FieldName = (Select FieldName From #FieldList Where ID = @Min)
SET @DymamicSQL = 'Update ' + @TableName + '
    SET ' + @FieldName + '  = ' + CONVERT(varchar,@EntityIDToRemain) + '
    WHERE CharIndex('','' + convert(varchar,'+@FieldName+') +'','' ,  '','+ @EntityIDToRemove+ ','') > 0'

exec (@DymamicSQL)

SET @Min = (Select Min(ID) From #FieldList Where ID > @Min)
END

Declare @CustomFieldIDs Table  
(  
  CustomFieldID int  
)  

insert into @CustomFieldIDs
select DISTINCT CustomFieldID from CustomFieldValues where EntityID = @EntityIDToRemain AND CapturedType = 1

update CustomFieldValues
set EntityID = @EntityIDToRemain
where CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDToRemove + ',') > 0 AND CapturedType = 1
AND CustomFieldID NOT IN (select CustomFieldID from @CustomFieldIDs)

delete from CustomFieldValues
where  CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDToRemove + ',') > 0
AND CustomFieldID IN (select CustomFieldID from @CustomFieldIDs)

Delete From Entity Where CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDToRemove + ',') > 0
GO