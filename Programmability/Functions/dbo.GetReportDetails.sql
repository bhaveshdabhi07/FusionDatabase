SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetReportDetails] (@ID as int, @type as varchar(50), @Today DATETIME)
RETURNS VARCHAR(8000) AS
BEGIN
	DECLARE @Desc VARCHAR(8000)
	SET @Desc = ''	

	IF UPPER(@Type) = 'ACTIVITY'
	BEGIN
		SET @Desc = dbo.GetLastActivity(@ID, @Today)
	END
	
	IF UPPER(@type) = 'NOTES'
	BEGIN
		SET @Desc = (SELECT TOP 1
						CONVERT(VARCHAR, CAST([DATE] as DATETIME), 111) + ' ' + CONVERT(VARCHAR, CAST([DATE] as DATETIME), 108) + ' - ' +
						isnull(u.firstname,'') + ' ' + isnull(u.Surname,'') + ' - ' +
						isnull([Description],'') + ' - ' +
						ISNULL(Notes,'')
					FROM Notes N
					LEFT JOIN Users u on u.UserID = n.createbyid
					WHERE n.EntityID = @ID
					ORDER BY Date DESC)
	END

	RETURN @Desc
END
GO