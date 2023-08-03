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
and o.name NOT IN ('EntityContact','CustomFieldValues','EntityContactDays')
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


DECLARE @CNT int = (Select COUNT(*) From CustomFieldValues CV
Left Join (Select * From CustomFieldValues Where EntityID = @EntityContactIDToRemain AND CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmContactDetails')) CV2
ON CV.CustomFieldID = CV2.CustomFieldID
Where CharIndex(',' + convert(varchar,CV.EntityID) +',' ,  ',' + @EntityIDContactToRemove + ',') > 0
AND CV.CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmContactDetails')
AND ISNULL(CV.Value,'') <> ''
AND CV2.CustomFieldValueID IS NULL)

IF (@Cnt > 0)
BEGIN
Insert Into CustomFieldValues (EntityID, CustomFieldId, CustomForm, Value, CapturedType)
Select
	@EntityContactIDToRemain,
	CV.CustomFieldID,
	MAX(CV.CustomForm),
	MAX(CV.Value),
	MAX(CV.CapturedType)
From CustomFieldValues CV
Left Join (Select * From CustomFieldValues Where EntityID = @EntityContactIDToRemain AND CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmContactDetails')) CV2
ON CV.CustomFieldID = CV2.CustomFieldID
Where CharIndex(',' + convert(varchar,CV.EntityID) +',' ,  ',' + @EntityIDContactToRemove + ',') > 0
AND CV.CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmContactDetails')
AND ISNULL(CV.Value,'') <> ''
AND CV2.CustomFieldValueID IS NULL
Group By CV.CustomFieldID
END

Update CV
Set Value = CV2.Value
From CustomFieldValues CV
Left Join (Select * From CustomFieldValues Where CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDContactToRemove + ',') > 0 AND CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmContactDetails')) CV2
ON CV.CustomFieldID = CV2.CustomFieldID
Where CV.EntityID = @EntityContactIDToRemain
AND ISNULL(CV.Value,'') = ''
AND ISNULL(CV2.Value,'') <> ''
AND CV.CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmContactDetails')


Delete from CustomFieldValues
where  CharIndex(',' + convert(varchar,EntityID) +',' ,  ',' + @EntityIDContactToRemove + ',') > 0
AND CustomForm IN (Select Top 1 FormID From CustomFieldForms Where FormName = 'frmContactDetails')


DECLARE @EntityContactID int
DECLARE @EntityID int
DECLARE @FirstName varchar(500)
DECLARE @Surname varchar(500)
DECLARE @Title int
DECLARE @Gender int
DECLARE @Email varchar(500)
DECLARE @BirthDate datetime
DECLARE @Phone1 varchar(20)
DECLARE @Cell varchar(20)
DECLARE @SalesConsID int
DECLARE @EntityTypeID int
DECLARE @Notes varchar(MAX)

DECLARE db_cursor CURSOR FOR

Select
EntityContactID,
EntityID,
FirstName,
Surname,
Title,
Gender,
Email,
BirthDate,
Phone1,
Cell,
SalesConsID,
EntityTypeID,
RecurringComment as Notes
From EntityContact
where CharIndex(',' + convert(varchar,EntityContactID) +',' ,  ',' + @EntityIDContactToRemove + ',') > 0
order by DateAdded

OPEN db_cursor  
FETCH NEXT FROM db_cursor INTO @EntityContactID,@EntityID, @FirstName ,@Surname ,@Title,@Gender,@Email,@BirthDate,@Phone1,@Cell,@SalesConsID,@EntityTypeID,@Notes

WHILE @@FETCH_STATUS = 0  
BEGIN  
     update EntityContact
set
EntityID = (CASE WHEN EntityID IS NULL THEN @EntityID ELSE EntityID END),
FirstName = (CASE WHEN ISNULL(FirstName,'') = '' THEN @FirstName ELSE FirstName END),
Surname = (CASE WHEN ISNULL(Surname,'') = '' THEN @Surname ELSE Surname END),
Title = (CASE WHEN Title IS NULL THEN @Title ELSE Title END),
Gender = (CASE WHEN Gender IS NULL THEN @Gender ELSE Gender END),
Email = (CASE WHEN ISNULL(Email,'') = '' THEN @Email ELSE Email END),
BirthDate = (CASE WHEN BirthDate IS NULL THEN @BirthDate ELSE BirthDate END),
Phone1 = (CASE WHEN ISNULL(Phone1,'') = '' THEN @Phone1 ELSE Phone1 END),
Cell = (CASE WHEN ISNULL(Cell,'') = '' THEN @Cell ELSE Cell END),
SalesConsID = (CASE WHEN SalesConsID IS NULL THEN @SalesConsID ELSE SalesConsID END),
EntityTypeID = (CASE WHEN EntityTypeID IS NULL THEN @EntityTypeID ELSE EntityTypeID END),
RecurringComment = (CASE WHEN RecurringComment IS NULL THEN Convert(ntext,@Notes) ELSE RecurringComment END)
where EntityContactID = @EntityContactIDToRemain

DECLARE @EntityContactDaysID int
set @EntityContactDaysID = (select MAX(EntityContactDaysID) from EntityContactDays where EntityContactID = @EntityContactIDToRemain)

IF(ISNULL(@EntityContactDaysID,0) = 0)
BEGIN
insert into EntityContactDays(EntityContactID,Sunday,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Interval,Frequency)
select top 1 @EntityContactIDToRemain,Sunday,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Interval,Frequency from EntityContactDays where EntityContactID = @EntityContactID order by EntityContactDaysID desc
END
ELSE
BEGIN
DECLARE @Sunday bit
DECLARE @Monday bit
DECLARE @Tuesday bit
DECLARE @Wednesday bit
DECLARE @Thursday bit
DECLARE @Friday bit
DECLARE @Saturday bit
DECLARE @Interval int
DECLARE @Frequency int

select TOP 1 @Sunday =Sunday,@Monday=Monday,@Tuesday=Tuesday,@Wednesday=Wednesday,@Thursday=Thursday,@Friday=Friday,@Saturday=Saturday,@Interval=Interval,@Frequency=Frequency from EntityContactDays where EntityContactID = @EntityContactID order by EntityContactDaysID desc

update EntityContactDays
set Sunday = (CASE WHEN ISNULL(Sunday,0)=0 THEN @Sunday ELSE Sunday END),
Monday=(CASE WHEN ISNULL(Monday,0)=0 THEN @Monday ELSE Monday END),
Tuesday = (CASE WHEN ISNULL(Tuesday,0)=0 THEN @Tuesday ELSE Tuesday END),
Wednesday=(CASE WHEN ISNULL(Wednesday,0)=0 THEN @Wednesday ELSE Wednesday END),
Thursday=(CASE WHEN ISNULL(Thursday,0)=0 THEN @Thursday ELSE Thursday END),
Friday=(CASE WHEN ISNULL(Friday,0)=0 THEN @Friday ELSE Friday END),
Saturday=(CASE WHEN ISNULL(Saturday,0)=0 THEN @Saturday ELSE Saturday END),
Interval=(CASE WHEN Interval IS NULL THEN @Interval ELSE Interval END),
Frequency=(CASE WHEN Frequency IS NULL THEN @Frequency ELSE Frequency END)
where EntityContactDaysID = @EntityContactDaysID
END

     FETCH NEXT FROM db_cursor INTO @EntityContactID,@EntityID, @FirstName ,@Surname ,@Title,@Gender,@Email,@BirthDate,@Phone1,@Cell,@SalesConsID,@EntityTypeID,@Notes
END

CLOSE db_cursor  
DEALLOCATE db_cursor

Delete From EntityContact Where CharIndex(',' + convert(varchar,EntityContactID) +',' ,  ',' + @EntityIDContactToRemove + ',') > 0
GO