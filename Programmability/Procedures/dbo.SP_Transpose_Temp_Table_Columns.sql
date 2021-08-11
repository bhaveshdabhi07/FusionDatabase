SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
 
CREATE PROCEDURE [dbo].[SP_Transpose_Temp_Table_Columns] (@TableName as varchar(max), @ColumnNameToTranspose as varchar(max), @TransposeValueColumnName as varchar(max))

AS 

--Created by		: Hal Fynn
--Created date		: 2019/10/23 12:46
--Last modified by	: Hal Fynn
--Last modified date: 2019/10/23 12:46


SET NOCOUNT ON
SET ANSI_WARNINGS OFF

DECLARE @SSQL as varchar(max) = ''
DECLARE @FieldList as varchar(max) =''
DECLARE @NewFieldList as varchar(max) =''
DECLARE @i as bigint = 0

IF OBJECT_ID(N'tempdb..#DistinctColumnList', N'U') IS NOT NULL 
BEGIN
	DROP TABLE #DistinctColumnList;
END
CREATE TABLE #DistinctColumnList 
(
	ID Int Identity (1,1),
	NewColumnNames varchar(max)
)

SET @SSQL = (SELECT 'INSERT INTO #DistinctColumnList (NewColumnNames) SELECT Distinct ['+ @ColumnNameToTranspose +'] FROM [' + @TableName + '] WHERE ['+ @ColumnNameToTranspose +']  is not NULL ORDER BY ['+ @ColumnNameToTranspose +'] Desc')
EXEC   (@SSQL)
 

--Begin transposing the columns:
SET @i = (SELECT max(ID) FROM #DistinctColumnList)
WHILE @i > 0 
BEGIN
	--Add the new column:
	SET @SSQL = (SELECT  Top 1 'ALTER TABLE [' + @TableName + '] ADD  ['+ NewColumnNames +'] MONEY ' FROM  #DistinctColumnList WHERE ID = @i)
	EXECUTE  (@SSQL)
	
	--Transpose the values into the new column:
	SET @SSQL = (SELECT  Top 1 'UPDATE [' + @TableName + '] SET   ['+ NewColumnNames +'] =  [' + @TransposeValueColumnName + '] WHERE  [' + @ColumnNameToTranspose + '] = ''' + NewColumnNames + ''' ' FROM  #DistinctColumnList WHERE ID = @i)
	EXECUTE (@SSQL)

	--Add the fields to the new fields list
	SET @NewFieldList = isnull(@NewFieldList,'') + ' sum(isnull([' + (SELECT  Top 1 NewColumnNames  FROM  #DistinctColumnList WHERE ID = @i)	+'],0)) as ['+ (SELECT  Top 1 NewColumnNames  FROM  #DistinctColumnList WHERE ID = @i) +'], '
	
	SET @i = @i -1
END
IF len(@NewFieldList) > 0
BEGIN
	SET @NewFieldList = LEFT(@NewFieldList, len(@NewFieldList) - 1)
END

SET @SSQL = 'ALTER TABLE [' + @TableName + '] DROP COLUMN ['+ @ColumnNameToTranspose +']'  +
			'ALTER TABLE [' + @TableName + '] DROP COLUMN ['+ @TransposeValueColumnName +']'
EXECUTE (@SSQL)


--Get a list of the original (non-transposed) fields
IF OBJECT_ID(N'tempdb..#OriginalColumnList', N'U') IS NOT NULL 
BEGIN
	DROP TABLE #OriginalColumnList;
END
CREATE TABLE #OriginalColumnList 
(
	ID Int identity (1,1),
	OriginalColumnNames varchar(max)
)



INSERT INTO #OriginalColumnList (OriginalColumnNames)
SELECT  name from tempdb.sys.columns where object_id = object_id('tempdb..' + @TableName) and name not in (SELECT NewColumnNames FROM  #DistinctColumnList) ORDER BY  column_id Desc

--Group the original columns together, and sum the new columns:
SET @i = (SELECT max(ID) FROM #OriginalColumnList )
WHILE @i > 0 
BEGIN
	--Add the fields to the list
	SET @FieldList = isnull(@FieldList,'') + '[' + (SELECT  Top 1 OriginalColumnNames  FROM  #OriginalColumnList WHERE ID = @i)	+'], '
	SET @i = @i -1
END
SET @FieldList = LEFT(@FieldList, len(@FieldList) - 1)



IF len(@NewFieldList) > 0 
BEGIN
	SET @SSQL =  'SELECT  ' +@FieldList + ', ' + @NewFieldList + ' INTO ##Transposed FROM ' + @TableName + ' GROUP BY ' + @FieldList
	EXECUTE  (@SSQL)
END



IF OBJECT_ID(N'tempdb..##Transposed', N'U') IS NOT NULL 
BEGIN
	SET @SSQL =  'DELETE FROM ' + @TableName  
	EXECUTE  (@SSQL)

	SET @SSQL =  'INSERT INTO ' + @TableName  + ' SELECT * FROM ##Transposed'
	EXECUTE  (@SSQL)

	DROP TABLE ##Transposed
END

DROP TABLE #OriginalColumnList
DROP TABLE #DistinctColumnList 



SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO