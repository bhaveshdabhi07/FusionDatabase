SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--SELECT MA.ModAssID, MA.ModuleID, M.ModuleName, M.StartDate, MA.StaffID, dbo.ConcatStaff(MA.ModuleID, MA.StaffID)
--FROM 
--	ModuleAssignees MA
--	RIGHT JOIN (SELECT ModuleID, ModuleName, StartDate FROM Modules) M ON MA.ModuleID = M.ModuleID
	----LEFT JOIN (SELECT StaffID, FirstName, Surname FROM Staff) S ON MA.StaffID = S.StaffID


--DROP FUNCTION dbo.ConcatStaff

CREATE FUNCTION [dbo].[ConcatStaff](@ModuleID INT, @StaffID AS INT)
RETURNS VARCHAR(200) AS
BEGIN
	DECLARE @Staff INT,
			@StaffName VARCHAR(200)
		
	SET @StaffName = ''
	
	--SELECT 
	--	@Staff = @StaffID  
	--FROM 
	--	ModuleAssignees MA		
	--WHERE ModuleID = @ModuleID AND StaffID <> @StaffID
	SELECT 
		@StaffName = isNull(S.FirstName,'') + ' ' + isNull(S.Surname,'')
	FROM 
		ModuleAssignees MA		
		LEFT JOIN (SELECT StaffID, FirstName, Surname FROM Staff) S ON MA.StaffID = S.StaffID
	WHERE ModuleID = @ModuleID AND MA.StaffID <> @StaffID
	
	IF LEN(@StaffName) > 0 
		BEGIN
			SELECT @StaffName = @StaffName + ';' + isNull(S.FirstName,'') + ' ' + isNull(S.Surname,'') FROM Staff S WHERE StaffID = @StaffID
		END
	
	RETURN @StaffName
END
GO