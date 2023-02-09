SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_SAVE_UDF_CONFIG]
@RoleID int = null,
@IsAdmin BIT = null,
@UserID INT = null,
@ModuleID int = null,
@StatusID int = null,
@GroupID INT = null,
@SubGroupID INT = null,
@Position INT = null,
@formID INT = null,
@isHidden BIT = null,
@UDFields UDFArray readonly

as

--Created by	: Harsh Mehta
--Created date	: 18-11-2022
--Modified by	: 
--Last modified : 	
--Comments		: 

DECLARE @UDFPermissionList Table
(
	PermissionID int
)

IF(ISNULL(@IsAdmin,0) = 1)
BEGIN
	IF(@RoleID IS NOT NULL)
	BEGIN
		DECLARE @UserIDs Table
		(
			UserID int
		)
		insert into @UserIDs
		select UserID from Users where UserlevelID = @RoleID

		insert into @UDFPermissionList
		select UDFPermissionID from UDFPermission where (UserID IN (select UserID from @UserIDs) OR RoleID = @RoleID) AND StatusID = @StatusID AND ModuleID = @ModuleID AND GroupID = @GroupID AND SubGroupID = @SubGroupID AND FormID = @formID

		delete from UDFPermissionFields where UDFPermissionID IN (select UDFPermissionID from @UDFPermissionList)
		delete from UDFPermission where UDFPermissionID IN (select UDFPermissionID from @UDFPermissionList)

		insert into UDFPermission(GroupID,Position,RoleID,SubGroupID,FormID,IsHidden,ModuleID,StatusID)
		values(@GroupID,@Position,@RoleID,@SubGroupID,@formID,@isHidden,@ModuleID,@StatusID)

		DECLARE @PermID INT = IDENT_CURRENT('UDFPermission')

		insert into UDFPermissionFields(CustomFieldID,UDFPermissionID,IsRequired,FieldPosition)
		select uf.FieldID,@PermID,uf.IsRequired,uf.FieldPosition from
		@UDFields uf
	END
	ELSE
	BEGIN
		insert into @UDFPermissionList
		select UDFPermissionID from UDFPermission where StatusID = @StatusID AND ModuleID = @ModuleID AND GroupID = @GroupID AND SubGroupID = @SubGroupID AND FormID = @formID

		delete from UDFPermissionFields where UDFPermissionID IN (select UDFPermissionID from @UDFPermissionList)
		delete from UDFPermission where UDFPermissionID IN (select UDFPermissionID from @UDFPermissionList)

		DECLARE @ULevelID int
 
		DECLARE DDCursor CURSOR FAST_FORWARD FOR
			select UserLevelID from UserLevel
 
		OPEN DDCursor
		FETCH NEXT FROM DDCursor INTO @ULevelID
		 
		WHILE @@FETCH_STATUS = 0
		BEGIN
			insert into UDFPermission(GroupID,Position,RoleID,SubGroupID,FormID,IsHidden,ModuleID,StatusID)
			values(@GroupID,@Position,@ULevelID,@SubGroupID,@formID,@isHidden,@ModuleID,@StatusID)

			DECLARE @PermID1 INT = IDENT_CURRENT('UDFPermission')

			insert into UDFPermissionFields(CustomFieldID,UDFPermissionID,IsRequired,FieldPosition)
			select uf.FieldID,@PermID1,uf.IsRequired,uf.FieldPosition from
			@UDFields uf
			FETCH NEXT FROM DDCursor INTO @ULevelID
		END
		CLOSE DDCursor
		DEALLOCATE DDCursor
	END
END
ELSE
BEGIN
	insert into @UDFPermissionList
	select UDFPermissionID from UDFPermission where UserID = @UserID AND StatusID = @StatusID AND ModuleID = @ModuleID AND GroupID = @GroupID AND SubGroupID = @SubGroupID AND FormID = @formID

	delete from UDFPermissionFields where UDFPermissionID IN (select UDFPermissionID from @UDFPermissionList)
	delete from UDFPermission where UDFPermissionID IN (select UDFPermissionID from @UDFPermissionList)

	insert into UDFPermission(GroupID,Position,UserID,SubGroupID,FormID,IsHidden,ModuleID,StatusID)
	values(@GroupID,@Position,@UserID,@SubGroupID,@formID,@isHidden,@ModuleID,@StatusID)

	DECLARE @PermID2 INT = IDENT_CURRENT('UDFPermission')

	insert into UDFPermissionFields(CustomFieldID,UDFPermissionID,IsRequired,FieldPosition)
	select uf.FieldID,@PermID,uf.IsRequired,uf.FieldPosition from
	@UDFields uf
END
GO