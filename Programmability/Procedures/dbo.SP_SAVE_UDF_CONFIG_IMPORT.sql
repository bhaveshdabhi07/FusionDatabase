SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_SAVE_UDF_CONFIG_IMPORT]
@GroupName nvarchar(max) = null,
@SubGroupName nvarchar(max) = null,
@Fieldname nvarchar(max) = null,
@FieldType nvarchar(max) = null,
@ControlType nvarchar(max) = null,
@FieldDescription nvarchar(max) = null,
@ListItems nvarchar(max) = null,
@qfType nvarchar(max) = null,
@formName nvarchar(max) = null,
@DoNotPrint BIT = null,
@SignatureRequired BIT = null,
@ImageRequired BIT = null,
@IsMinimized BIT = null,
@Position int = null,
@IsHidden BIT = null,
@isRequired BIT = null,
@FieldPosition int = null,
@UserLevel nvarchar(max) = null,
@Status nvarchar(max) = null,
@StatusClass nvarchar(max) = null,
@ModuleID int = null
as

--Created by	: Harsh Mehta
--Created date	: 18-11-2022
--Modified by	: dylan	
--Last modified : 2023/02/09
--Comments		: fixed so it actaully saves any data at all

DECLARE @UserLevelID int = null
DECLARE @GroupID int = null
DECLARE @SubGroupID int = null
DECLARE @FormID int = null
DECLARE @CustomFieldID int = null
DECLARE @UDFPermissionID int = null
DECLARE @UDFPermissionFieldID int = null
DECLARE @StatusID int = null

IF(RTRIM(LTRIM(ISNULL(@UserLevel,''))) != '')
BEGIN 
	set @UserLevelID = (select top 1 UserLevelID from UserLevel where UserLevel = @UserLevel)
	IF(@UserLevelID IS NULL)
	BEGIN
		insert into UserLevel(Userlevel)
		values(@UserLevel)
		set @UserLevelID = IDENT_CURRENT('UserLevel')
	END
END
IF(RTRIM(LTRIM(ISNULL(@GroupName,''))) != '')
BEGIN 
	set @GroupID = (select top 1 LookupID from Lookup where Value = @GroupName AND Class = 'udGroups')
	IF(@GroupID IS NULL)
	BEGIN
		insert into Lookup(Class,Value)
		values('udGroups',@GroupName)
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
	set @FormID = (select top 1 formID from CustomFieldForms where formName = @formName)
	IF(@FormID IS NULL)
	BEGIN
		insert into CustomFieldForms(formName)
		values(@formName)
		set @FormID = IDENT_CURRENT('CustomFieldForms')
	END
END
IF(RTRIM(LTRIM(ISNULL(@Status,''))) != '')
BEGIN 
	set @StatusID = (select top 1 LookupID from Lookup where Value = @Status AND Class = @StatusClass)
	IF(@StatusID IS NULL)
	BEGIN
		insert into Lookup(Class,Value)
		values(@StatusClass,@Status)
		set @StatusID = IDENT_CURRENT('Lookup')
	END
END

set @CustomFieldID = (select TOP 1 CustomFieldID from CustomFields where FormName = @FormID AND GroupID = @GroupID AND SubGroupID = @SubGroupID AND Fieldname = @Fieldname)
IF(@CustomFieldID IS NULL)
BEGIN
	insert into CustomFields(FormName,GroupID,SubGroupID,Fieldname,FieldType,ControlType,ListItems,qfType,DoNotPrint,FieldDescription,SignatureRequired,ImageRequired)
	values(@FormID,@GroupID,@SubGroupID,@Fieldname,@FieldType,@ControlType,@ListItems,@qfType,@DoNotPrint,@FieldDescription,@SignatureRequired,@ImageRequired)
	set @CustomFieldID = IDENT_CURRENT('CustomFields')
END
ELSE
BEGIN
	update CustomFields
	set Fieldname = @Fieldname,FieldType = @FieldType,ControlType = @ControlType,
	ListItems = @ListItems,qfType = @qfType,DoNotPrint = @DoNotPrint,FieldDescription = @FieldDescription,SignatureRequired = @SignatureRequired,
	ImageRequired = @ImageRequired
	where CustomFieldID = @CustomFieldID
END

set @UDFPermissionID = 
(select UDFPermissionID 
from UDFPermission 
where ((@UserLevelID IS NOT NULL AND RoleID = @UserLevelID)) 
			AND ((RTRIM(LTRIM(ISNULL(@Status,''))) = '' AND StatusID IS NULL) OR (StatusID = @StatusID)) 
			AND ModuleID = @ModuleID 
			AND GroupID = @GroupID 
			AND SubGroupID = @SubGroupID 
			AND FormID = @formID)

IF(@UDFPermissionID IS NULL)
BEGIN
	insert into UDFPermission(GroupID,Position,RoleID,SubGroupID,FormID,IsHidden,ModuleID,StatusID)
	values(@GroupID,@Position,@UserLevelID,@SubGroupID,@formID,@isHidden,@ModuleID,@StatusID)
	set @UDFPermissionID = IDENT_CURRENT('UDFPermission')
END
ELSE
BEGIN
	update UDFPermission
	set Position = @Position,RoleID = @UserLevelID,IsHidden = @IsHidden,StatusID = @StatusID
	where UDFPermissionID = @UDFPermissionID
END

set @UDFPermissionFieldID = (select top 1 FieldPermissionID from UDFPermissionFields where CustomFieldID = @CustomFieldID AND UDFPermissionID = @UDFPermissionID)
IF(@UDFPermissionFieldID IS NULL)
BEGIN
	insert into UDFPermissionFields(CustomFieldID,UDFPermissionID,IsRequired,FieldPosition)
	values(@CustomFieldID,@UDFPermissionID,@isRequired,@FieldPosition)
END
ELSE 
BEGIN
	update UDFPermissionFields
	set IsRequired = @isRequired,FieldPosition = @FieldPosition
	where FieldPermissionID = @UDFPermissionFieldID
END

	
GO