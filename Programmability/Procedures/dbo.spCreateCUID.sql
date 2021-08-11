SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[spCreateCUID] @Object varchar(127), @ElemName varchar(127), @Code varchar(127), @CUID INT OUTPUT
AS
	SET TRANSACTION ISOLATION LEVEL SERIALIZABLE
	BEGIN TRANSACTION CUID

	If not Exists(Select LastUsedID FROM glUniqueID 	Where ((Object = @Object) AND (ElemName = @ElemName) AND (Code = @Code)))
		INSERT INTO glUniqueID (Object, ElemName, Code, LastUsedID) Values (@Object, @ElemName, @Code, 0)

	/* Create Site Wide Identifier */
	UPDATE glUniqueID SET LastUsedID = LastUsedID + 1 
		Where ((Object = @Object) AND (ElemName = @ElemName) AND (Code = @Code))
	/* Read Site Wide Identifier */
	Select @CUID = LastUsedID FROM glUniqueID
		Where ((Object = @Object) AND (ElemName = @ElemName) AND (Code = @Code))

	COMMIT TRANSACTION CUID
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED
GO