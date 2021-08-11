SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[sp_FileExists](@path varchar(512))
AS
BEGIN
SET NOCount ON
     DECLARE @result INT EXEC master.dbo.xp_fileexist @path, @result OUTPUT SELECT @result as [Exists]
SET NOCount OFF
END;
GO