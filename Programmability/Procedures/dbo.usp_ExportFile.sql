SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[usp_ExportFile] (
   @FileID NVARCHAR (1000)
   ,@FileFolderPath NVARCHAR(max)
   ,@sFilename NVARCHAR(1000)
   )
AS
BEGIN
   DECLARE @FileData VARBINARY (max);
   DECLARE @Path2OutFile NVARCHAR (max);
   DECLARE @Obj INT

   SET NOCOUNT ON

   SELECT @FileData = (
         SELECT convert (VARBINARY (max), FileData, 1)
         FROM _TempDMS
         WHERE FileID = @FileID
         );

   SET @Path2OutFile = (
         @FileFolderPath+
         '\'+
          @sFilename
         );
    BEGIN TRY
     EXEC sp_OACreate 'ADODB.Stream' ,@Obj OUTPUT;
     EXEC sp_OASetProperty @Obj ,'Type',1;
     EXEC sp_OAMethod @Obj,'Open';
     EXEC sp_OAMethod @Obj,'Write', NULL, @FileData;
     EXEC sp_OAMethod @Obj,'SaveToFile', NULL, @Path2OutFile, 2;
     EXEC sp_OAMethod @Obj,'Close';
     EXEC sp_OADestroy @Obj;
    END TRY
    
BEGIN CATCH
  EXEC sp_OADestroy @Obj;
END CATCH

   SET NOCOUNT OFF
END
GO