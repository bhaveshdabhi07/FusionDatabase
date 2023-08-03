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
AND (c.name like 'EntityID' OR c.name like 'SupplierID' OR c.name like 'ClientID' OR c.name like 'CompanyID' OR C.Name LIKE 'CallLogEntityID' )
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


DECLARE @CNT int = (Select COUNT(*) From CustomFieldValues CV
Left Join (Select * From CustomFieldValues Where EntityID = @EntityIDToRemain AND CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmEntityDetails')) CV2
ON CV.CustomFieldID = CV2.CustomFieldID
Where CharIndex(',' + convert(varchar,CV.EntityID) +',' ,  ',' + @EntityIDToRemove + ',') > 0
AND CV.CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmEntityDetails')
AND ISNULL(CV.Value,'') <> ''
AND CV2.CustomFieldValueID IS NULL)

IF (@Cnt > 0)
BEGIN
Insert Into CustomFieldValues (EntityID, CustomFieldId, CustomForm, Value, CapturedType)
Select
	@EntityIDToRemain,
	CV.CustomFieldID,
	MAX(CV.CustomForm),
	MAX(CV.Value),
	MAX(CV.CapturedType)
From CustomFieldValues CV
Left Join (Select * From CustomFieldValues Where EntityID = @EntityIDToRemain AND CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmEntityDetails')) CV2
ON CV.CustomFieldID = CV2.CustomFieldID
Where CharIndex(',' + convert(varchar,CV.EntityID) +',' ,  ',' + @EntityIDToRemove + ',') > 0
AND CV.CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmEntityDetails')
AND ISNULL(CV.Value,'') <> ''
AND CV2.CustomFieldValueID IS NULL
Group By CV.CustomFieldID
END

Update CV
Set Value = CV2.Value
From CustomFieldValues CV
Left Join (Select * From CustomFieldValues Where CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDToRemove + ',') > 0 AND CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmEntityDetails')) CV2
ON CV.CustomFieldID = CV2.CustomFieldID
Where CV.EntityID = @EntityIDToRemain
AND ISNULL(CV.Value,'') = ''
AND ISNULL(CV2.Value,'') <> ''
AND CV.CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmEntityDetails')


Delete from CustomFieldValues
where  CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDToRemove + ',') > 0
AND CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmEntityDetails')


DECLARE @EntityID int
DECLARE @Company varchar(500)
DECLARE @LegalName varchar(500)
DECLARE @accountnum varchar(500)
DECLARE @Switchboard varchar(500)
DECLARE @comptel varchar(500)
DECLARE @Fax varchar(500)
DECLARE @website varchar(500)
DECLARE @Email varchar(500)
DECLARE @BusCatID int
DECLARE @TypeID int
DECLARE @EntityTypeID int
DECLARE @entitysubtypeid int
DECLARE @SalesConsID int
DECLARE @AccStatID int
DECLARE @Comments varchar(MAX)
DECLARE @ABCCatID int
DECLARE @IndustryID int
DECLARE @AlternateCompanyID int
DECLARE @SalesValueID int
DECLARE @SalesTeleID int
DECLARE @SalesSolutionID int
DECLARE @SalesRegionID int
DECLARE @ReportCategoryID int

DECLARE db_cursor CURSOR FOR

Select
EntityID,
Company,
LegalName,
accountnum,
Switchboard,
comptel,
Fax,
website,
Email,
BusCatID,
TypeID,
EntityTypeID,
entitysubtypeid,
SalesConsID,
AccStatID,
Comments,
ABCCatID,
IndustryID,
AlternateCompanyID,
SalesValueID,
SalesTeleID,
SalesSolutionID,
SalesRegionID,
ReportCategoryID
From Entity
where CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDToRemove + ',') > 0
order by DateAdded

OPEN db_cursor  
FETCH NEXT FROM db_cursor INTO @EntityID,@Company, @LegalName ,@accountnum ,@Switchboard,@comptel,@Fax,@website,@Email,@BusCatID,@TypeID,@EntityTypeID,
@entitysubtypeid,@SalesConsID,@AccStatID,@Comments,@ABCCatID,@IndustryID,@AlternateCompanyID,@SalesValueID,@SalesTeleID,@SalesSolutionID,@SalesRegionID,@ReportCategoryID

WHILE @@FETCH_STATUS = 0  
BEGIN  
     update Entity
set
Company = (CASE WHEN ISNULL(Company,'') = '' THEN @Company ELSE Company END),
LegalName = (CASE WHEN ISNULL(LegalName,'') = '' THEN @LegalName ELSE LegalName END),
accountnum = (CASE WHEN ISNULL(accountnum,'') = '' THEN @accountnum ELSE accountnum END),
Switchboard = (CASE WHEN ISNULL(Switchboard,'') = '' THEN @Switchboard ELSE Switchboard END),
comptel = (CASE WHEN ISNULL(comptel,'') = '' THEN @comptel ELSE comptel END),
Fax = (CASE WHEN ISNULL(Fax,'') = '' THEN @Fax ELSE Fax END),
website = (CASE WHEN ISNULL(website,'') = '' THEN @website ELSE website END),
Email = (CASE WHEN ISNULL(Email,'') = '' THEN @Email ELSE Email END),
BusCatID = (CASE WHEN BusCatID IS NULL THEN @BusCatID ELSE BusCatID END),
TypeID = (CASE WHEN TypeID IS NULL THEN @TypeID ELSE TypeID END),
EntityTypeID = (CASE WHEN EntityTypeID IS NULL THEN @EntityTypeID ELSE EntityTypeID END),
entitysubtypeid = (CASE WHEN entitysubtypeid IS NULL THEN @entitysubtypeid ELSE entitysubtypeid END),
SalesConsID = (CASE WHEN SalesConsID IS NULL THEN @SalesConsID ELSE SalesConsID END),
AccStatID = (CASE WHEN AccStatID IS NULL THEN @AccStatID ELSE AccStatID END),
Comments = (CASE WHEN ISNULL(Comments,'') = '' THEN @Comments ELSE Comments END),
ABCCatID = (CASE WHEN ABCCatID IS NULL THEN @ABCCatID ELSE ABCCatID END),
IndustryID = (CASE WHEN IndustryID IS NULL THEN @IndustryID ELSE IndustryID END),
AlternateCompanyID = (CASE WHEN AlternateCompanyID IS NULL THEN @AlternateCompanyID ELSE AlternateCompanyID END),
SalesValueID = (CASE WHEN SalesValueID IS NULL THEN @SalesValueID ELSE SalesValueID END),
SalesTeleID = (CASE WHEN SalesTeleID IS NULL THEN @SalesTeleID ELSE SalesTeleID END),
SalesSolutionID = (CASE WHEN SalesSolutionID IS NULL THEN @SalesSolutionID ELSE SalesSolutionID END),
SalesRegionID = (CASE WHEN SalesRegionID IS NULL THEN @SalesRegionID ELSE SalesRegionID END),
ReportCategoryID = (CASE WHEN ReportCategoryID IS NULL THEN @ReportCategoryID ELSE ReportCategoryID END)
where EntityID = @EntityIDToRemain


     FETCH NEXT FROM db_cursor INTO  @EntityID,@Company, @LegalName ,@accountnum ,@Switchboard,@comptel,@Fax,@website,@Email,@BusCatID,@TypeID,@EntityTypeID,
@entitysubtypeid,@SalesConsID,@AccStatID,@Comments,@ABCCatID,@IndustryID,@AlternateCompanyID,@SalesValueID,@SalesTeleID,@SalesSolutionID,@SalesRegionID,@ReportCategoryID
END

CLOSE db_cursor  
DEALLOCATE db_cursor

Delete From Entity Where CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDToRemove + ',') > 0
GO