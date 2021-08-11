SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[GetTaskAssignedUsers](@sID varchar(30)) Returns varchar(500)
as
BEGIN
	DECLARE @sRET varchar(500)
	DECLARE @tID int
	DECLARE @sAssigned as varchar(500)
	DECLARE @i as int
	set @i = 0
	set @sRET = ''
	set @tID = RIGHT(@sID, LEN(@sID) - 2)
	Declare ass_username CURSOR FOR
	SELECT ISNULL(Firstname,'') + ' ' + ISNULL(Surname, '') FROM DeveloperTasks
	LEFT JOIN Users on userid = developerid
	where taskreminderid = @tID

	OPEN ass_username
	FETCH NEXT FROM ass_username INTO @sAssigned
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		IF @i = 0
		BEGIN
			set @sRET = @sAssigned
			
		END
		ELSE
		BEGIN
			set @sRET = @sRET + ', ' + @sAssigned
			
		END
		set @i = @i + 1
		FETCH NEXT FROM ass_username INTO @sAssigned
	END
	CLOSE ass_username
	DEALLOCATE ass_username
	RETURN @sRET
END
GO