SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_PopulateGenericReportData]
(
	@ReportType varchar(100),
	@ReportID varchar(100)
)
AS

--------------------------------------------------
--CREATED BY		:		Freddy Schlechter
--CREATED DATE		:		2021-04-15
--MODIFIED BY		:		
--MODIEFIED DATE	:		
--COMMENTS			:		Initial Creation
--------------------------------------------------

----Test VARS
--DECLARE @ReportType varchar(100) = 'Unlinked Accounts'
--DECLARE @ReportID varchar(100) = '1'
DECLARE @IDCount int = LEN(@ReportID)


DECLARE @SSQL varchar(max)
DECLARE @SSelect varchar(max)
SELECT @SSelect = SUBSTRING((SELECT '['+ CONVERT(varchar,S.ColumnNum) +'] AS ['+ S.ColumnName +'],'
					FROM GenericReportSchemaTable S
					WHERE S.REPORTTYPE = @ReportType
					FOR XML PATH ('')),1,1000)
SET @SSelect = LEFT(@SSelect,LEN(@SSelect)-1)


SET @SSQL = 'SELECT ' + @SSelect + ' FROM GenericReportDataTable D Where D.ReportType = ''' + @ReportType + ''' AND RIGHT(ID,''' + CONVERT(varchar,@IDCount) + ''') = ''' + @ReportID + ''''

EXEC (@SSQL)
GO