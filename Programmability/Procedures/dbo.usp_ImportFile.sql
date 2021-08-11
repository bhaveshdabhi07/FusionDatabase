SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[usp_ImportFile] (
     @FileID NVARCHAR (1000)
   , @FileFolderPath NVARCHAR (max)
   , @sFilename NVARCHAR (1000)
   )
AS
BEGIN
   DECLARE @Path2OutFile NVARCHAR (max);
   DECLARE @tsql NVARCHAR (max);
   SET NOCOUNT ON
   SET @Path2OutFile = (
         @FileFolderPath+
         '\'+
          @sFilename
         );
   SET @tsql = 'insert into _TempDMS (FileID, sFileName, FileData) ' +
               ' SELECT ' + '''' + @FileID + '''' + ',' + '''' + @sFilename + '''' + ', * ' + 
               'FROM Openrowset( Bulk ' + '''' + @Path2OutFile + '''' + ', Single_Blob) as img'
   EXEC (@tsql)
   SET NOCOUNT OFF
END
GO