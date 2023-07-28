SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_SAVE_UDF_IMPORT_DATA]
@formName nvarchar(max) = null,
@GroupName nvarchar(max) = null,
@IsWebForm BIT = null,
@TempID int = null,
@SubGroupName nvarchar(max) = null,
@Fieldname nvarchar(max) = null,
@Fieldtype nvarchar(max) = null,
@ControlType nvarchar(max) = null,
@FieldDescription nvarchar(max) = null,
@ListItems nvarchar(max) = null,
@qfType nvarchar(max) = null,
@Order int = null,
@SignatureRequired BIT = null,
@ImageRequired BIT = null
as

--Created by	: Harsh Mehta
--Created date	: 26-07-2023
--Modified by	: 	
--Last modified : 
--Comments		: 

DECLARE @UserLevelID int = null
DECLARE @GroupID int = null
DECLARE @SubGroupID int = null
DECLARE @FormID int = null
DECLARE @CustomFieldID int = null
IF(RTRIM(LTRIM(ISNULL(@GroupName,''))) != '')
BEGIN 
	set @GroupID = (select top 1 LookupID from Lookup where Value = @GroupName AND Class = 'udGroups')
	IF(@GroupID IS NULL)
	BEGIN
		insert into Lookup(Class,Value,OrAlternative)
		values('udGroups',@GroupName,ISNULL(@IsWebForm,0))
		set @GroupID = IDENT_CURRENT('Lookup')
	END
END
IF(RTRIM(LTRIM(ISNULL(@SubGroupName,''))) != '')
BEGIN 
	set @SubGroupID = (select top 1 LinkLookupID from LinkLookup where Value = @SubGroupName AND class = 'udfsubgroup' AND LinkedTo = @GroupID)
	IF(@SubGroupID IS NULL)
	BEGIN
		insert into LinkLookup(class,Value,LinkedTo)
		values('udfsubgroup',@SubGroupName,@GroupID)
		set @SubGroupID = IDENT_CURRENT('LinkLookup')
	END
END
IF(RTRIM(LTRIM(ISNULL(@formName,''))) != '')
BEGIN 
	set @FormID = (select top 1 formID from CustomFieldForms where DisplayName = @formName)
	IF(@FormID IS NULL)
	BEGIN
		insert into CustomFieldForms(formName)
		values(@formName)
		set @FormID = IDENT_CURRENT('CustomFieldForms')
	END
END
--set @CustomFieldID = (select TOP 1 CustomFieldID from CustomFields where FormName = @FormID AND GroupID = @GroupID AND SubGroupID = @SubGroupID AND Fieldname = @Fieldname)
--IF(@CustomFieldID IS NULL)
--BEGIN
	insert into CustomFields(FormName,GroupID,SubGroupID,Fieldname,FieldType,ControlType,ListItems,qfType,[Order],FieldDescription,SignatureRequired,ImageRequired,TempID)
	values(@FormID,@GroupID,@SubGroupID,@Fieldname,@Fieldtype,@ControlType,@ListItems,@qfType,@Order,@FieldDescription,@SignatureRequired,@ImageRequired,@TempID)
	set @CustomFieldID = IDENT_CURRENT('CustomFields')
--END
--ELSE
--BEGIN
--	update CustomFields
--	set Fieldname = @Fieldname,ControlType = @ControlType,FieldType = @Fieldtype,
--	ListItems = @ListItems,qfType = @qfType,[Order] = @Order,FieldDescription = @FieldDescription,SignatureRequired = @SignatureRequired,
--	ImageRequired = @ImageRequired,TempID = @TempID
--	where CustomFieldID = @CustomFieldID
--END
GO