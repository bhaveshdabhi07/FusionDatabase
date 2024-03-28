SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

-- =============================================
-- Author:		Jarod Haroduin
-- Create date: 2024/02/07
-- Description:	Saves a file to a location on disk 
-- =============================================
CREATE PROCEDURE [dbo].[SP_FileManagement_SaveToDisk] 
	-- Add the parameters for the stored procedure here
	@FileData VARBINARY (max), 
	@OutputPath nvarchar(1000)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	DECLARE @Path2OutFile NVARCHAR (max);
	DECLARE @Obj INT
	Declare @result int = -1
	SET NOCOUNT ON
	
    BEGIN TRY
		EXEC sp_OACreate 'ADODB.Stream' ,@Obj OUTPUT;
		EXEC sp_OASetProperty @Obj ,'Type',1;
		EXEC sp_OAMethod @Obj,'Open';
		EXEC sp_OAMethod @Obj,'Write', NULL, @FileData;
		EXEC sp_OAMethod @Obj,'SaveToFile', NULL, @OutputPath, 2;
		EXEC sp_OAMethod @Obj,'Close';
		EXEC sp_OADestroy @Obj;
		set @result = 1
    END TRY
    
BEGIN CATCH
	EXEC sp_OADestroy @Obj;
	set @result = 0
END CATCH

select @result as [Result]
END
GO