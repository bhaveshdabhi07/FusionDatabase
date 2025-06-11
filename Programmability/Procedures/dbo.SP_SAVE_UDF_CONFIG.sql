SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_SAVE_UDF_CONFIG]
@RoleID int = null,
@IsAdmin BIT = null,
@UserID INT = null,
@ModuleID int = null,
@StatusID int = null,
@TypeID int = null,
@SubTypeID int = null,
@GroupID INT = null,
@SubGroupID INT = null,
@Position INT = null,
@formID INT = null,
@isHidden BIT = null,
@saveType varchar(10) = null,
@UDFields UDFArray readonly

as

--Created by	: Harsh Mehta
--Created date	: 18-11-2022
--Modified by	: Bhavesh Dabhi	
--Last modified : 2025/06/11
--Comments		: Added conditions for @saveType = ''

DECLARE @UDFPermissionList Table
(
	PermissionID int
)

--table and variabale for outputting all correct IDs
DECLARE @PermID Table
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
		select UDFPermissionID 
		from UDFPermission 
		where (UserID IN (select UserID from @UserIDs) OR RoleID = @RoleID) 
					AND ((@saveType!='all' AND ((@saveType = 'status' AND ((@StatusID IS NULL AND StatusID IS NULL) OR (StatusID = @StatusID))) OR
					(@saveType = 'type' AND ((@TypeID IS NULL AND TypeID IS NULL) OR (TypeID = @TypeID))) OR
					(@saveType = 'subtype' AND ((@SubTypeID IS NULL AND SubTypeID IS NULL) OR (SubTypeID = @SubTypeID))))) 
					OR (@saveType='all' 
					AND ((@StatusID IS NULL AND StatusID IS NULL) OR (StatusID = @StatusID))
					AND ((@TypeID IS NULL AND TypeID IS NULL) OR (TypeID = @TypeID)
					AND ((@SubTypeID IS NULL AND SubTypeID IS NULL) OR (SubTypeID = @SubTypeID))
					))
					or @saveType=''
					)
					AND ModuleID = @ModuleID 
					AND GroupID = @GroupID 
					AND SubGroupID = @SubGroupID 
					AND FormID = @formID

		delete from UDFPermissionFields where UDFPermissionID IN (select PermissionID from @UDFPermissionList)
		delete from UDFPermission where UDFPermissionID IN (select PermissionID from @UDFPermissionList)

		insert into UDFPermission(GroupID,Position,RoleID,SubGroupID,FormID,IsHidden,ModuleID,StatusID,TypeID,SubTypeID)
		OUTPUT inserted.UDFPermissionID INTO @PermID
		values(@GroupID,@Position,@RoleID,@SubGroupID,@formID,@isHidden,@ModuleID,@StatusID,@TypeID,@SubTypeID)

		DECLARE @PermIDI INT
		SET @PermIDI = (SELECT MAX(PermissionID) FROM @PermID)

		insert into UDFPermissionFields(CustomFieldID,UDFPermissionID,IsRequired,FieldPosition,IsDisabled)
		select uf.FieldID,@PermIDI,uf.IsRequired,uf.FieldPosition,uf.IsDisabled from
		@UDFields uf

		DELETE FROM @PermID
	END
	ELSE
	BEGIN
		insert into @UDFPermissionList
		select UDFPermissionID 
		from UDFPermission 
		where ((@saveType!='all' AND ((@saveType = 'status' AND ((@StatusID IS NULL AND StatusID IS NULL) OR (StatusID = @StatusID)))
				OR (@saveType = 'type' AND ((@TypeID IS NULL AND TypeID IS NULL) OR (TypeID = @TypeID))) 
				OR (@saveType = 'subtype' AND ((@SubTypeID IS NULL AND SubTypeID IS NULL) OR (SubTypeID = @SubTypeID)))))
				OR (@saveType='all' 
					AND ((@StatusID IS NULL AND StatusID IS NULL) OR (StatusID = @StatusID))
					AND ((@TypeID IS NULL AND TypeID IS NULL) OR (TypeID = @TypeID)
					AND ((@SubTypeID IS NULL AND SubTypeID IS NULL) OR (SubTypeID = @SubTypeID))
					))
					or @saveType =''
					)
				AND ModuleID = @ModuleID 
				AND GroupID = @GroupID 
				AND SubGroupID = @SubGroupID 
				AND FormID = @formID

		delete from UDFPermissionFields where UDFPermissionID IN (select PermissionID from @UDFPermissionList)
		delete from UDFPermission where UDFPermissionID IN (select PermissionID from @UDFPermissionList)

		DECLARE @ULevelID int
 
		DECLARE DDCursor CURSOR FAST_FORWARD FOR
			select UserLevelID from UserLevel
 
		OPEN DDCursor
		FETCH NEXT FROM DDCursor INTO @ULevelID
		 
		WHILE @@FETCH_STATUS = 0
		BEGIN
			insert into UDFPermission(GroupID,Position,RoleID,SubGroupID,FormID,IsHidden,ModuleID,StatusID,TypeID,SubTypeID)
			OUTPUT inserted.UDFPermissionID INTO @PermID
			values(@GroupID,@Position,@ULevelID,@SubGroupID,@formID,@isHidden,@ModuleID,@StatusID,@TypeID,@SubTypeID)

			DECLARE @PermID2 INT
			SET @PermID2 = (SELECT MAX(PermissionID) FROM @PermID)

			insert into UDFPermissionFields(CustomFieldID,UDFPermissionID,IsRequired,FieldPosition,IsDisabled)
			select uf.FieldID,@PermID2,uf.IsRequired,uf.FieldPosition,uf.IsDisabled from
			@UDFields uf

			DELETE FROM @PermID

			FETCH NEXT FROM DDCursor INTO @ULevelID
		END
		CLOSE DDCursor
		DEALLOCATE DDCursor

		insert into UDFPermission(GroupID,Position,RoleID,SubGroupID,FormID,IsHidden,ModuleID,StatusID,TypeID,SubTypeID)
		OUTPUT inserted.UDFPermissionID INTO @PermID
		values(@GroupID,@Position,null,@SubGroupID,@formID,@isHidden,@ModuleID,@StatusID,@TypeID,@SubTypeID)

		DECLARE @PermID3 INT
		SET @PermID3 = (SELECT MAX(PermissionID) FROM @PermID)

		insert into UDFPermissionFields(CustomFieldID,UDFPermissionID,IsRequired,FieldPosition,IsDisabled)
		select uf.FieldID,@PermID3,uf.IsRequired,uf.FieldPosition,uf.IsDisabled from
		@UDFields uf

		DELETE FROM @PermID
	END
END
ELSE
BEGIN
	insert into @UDFPermissionList
	select UDFPermissionID from UDFPermission where UserID = @UserID 
	AND ((@saveType!='all'  AND ((@saveType = 'status' AND StatusID = @StatusID)
				OR (@saveType = 'type' AND TypeID = @TypeID) 
				OR (@saveType = 'subtype' AND SubTypeID = @SubTypeID)))
				OR (@saveType='all' 
					AND ((@StatusID IS NULL AND StatusID IS NULL) OR (StatusID = @StatusID))
					AND ((@TypeID IS NULL AND TypeID IS NULL) OR (TypeID = @TypeID)
					AND ((@SubTypeID IS NULL AND SubTypeID IS NULL) OR (SubTypeID = @SubTypeID))
					))
					OR @saveType =''
					)
	AND ModuleID = @ModuleID AND GroupID = @GroupID AND SubGroupID = @SubGroupID AND FormID = @formID

	delete from UDFPermissionFields where UDFPermissionID IN (select UDFPermissionID from @UDFPermissionList)
	delete from UDFPermission where UDFPermissionID IN (select UDFPermissionID from @UDFPermissionList)

	insert into UDFPermission(GroupID,Position,UserID,SubGroupID,FormID,IsHidden,ModuleID,StatusID,TypeID,SubTypeID)
	OUTPUT inserted.UDFPermissionID INTO @PermID
	values(@GroupID,@Position,@UserID,@SubGroupID,@formID,@isHidden,@ModuleID,@StatusID,@TypeID,@SubTypeID)

	SET @PermIDI = (SELECT MAX(PermissionID) FROM @PermID)

	insert into UDFPermissionFields(CustomFieldID,UDFPermissionID,IsRequired,FieldPosition,IsDisabled)
	select uf.FieldID,@PermIDI,uf.IsRequired,uf.FieldPosition,uf.IsDisabled from
	@UDFields uf

	DELETE FROM @PermID
END
GO