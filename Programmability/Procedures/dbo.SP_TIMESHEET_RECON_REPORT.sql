SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_TIMESHEET_RECON_REPORT]

AS

--pivot cols
DECLARE @query		NVARCHAR(MAX)
DECLARE @temptablequery		NVARCHAR(MAX)
DECLARE @cols		NVARCHAR(MAX)
DECLARE @temptablecols NVARCHAR(MAX)
DECLARE @selcols	NVARCHAR(MAX)
DECLARE @EmptyCols  NVARCHAR(MAX)
DECLARE @totalinserts  NVARCHAR(MAX)

SELECT @selcols = COALESCE (@selcols + ',' + Name + ' AS [' + Colname + ']', 
										'' + Name + ' AS [' + Colname + ']')
               FROM 
               (SELECT DISTINCT 
					'SUM([' + [Billing Status] + '])' As Name,
					[Billing Status] + ' Hours' As Colname,
					1 as Rank
                FROM _TempTimesheetRecon T
				WHERE [Billing Status] IS NOT NULL

				) PV 
				Order BY Colname,Rank

               


SELECT @cols = COALESCE (@cols + ',[' + Colname + ']', 
								  '[' + Colname + ']')
               FROM    
                (SELECT DISTINCT 
					[Billing Status] As Colname,
					1 as Rank
                FROM _TempTimesheetRecon T
				WHERE [Billing Status] IS NOT NULL
				
				) PV 
               ORDER BY Rank

SELECT @temptablecols = COALESCE (@temptablecols + ',[' + Colname + '] float', 
								  '[' + Colname + '] float')
               FROM    
                (SELECT DISTINCT 
					[Billing Status] As Colname,
					1 as Rank
                FROM _TempTimesheetRecon T
				WHERE [Billing Status] IS NOT NULL
				
				) PV 
               ORDER BY Rank

SELECT @EmptyCols = COALESCE (@EmptyCols + ', NULL AS [' + Colname + ' Hours]',  'NULL AS [' + Colname + ' Hours]')
               FROM    
                (SELECT DISTINCT 
					[Billing Status] As Colname,
					1 as Rank
                FROM _TempTimesheetRecon T
				WHERE [Billing Status] IS NOT NULL
				
				) PV 
               ORDER BY Rank

IF OBJECT_ID('_TempTimesheetReconResults', 'U') IS NOT NULL
BEGIN
    DROP TABLE _TempTimesheetReconResults;
END
SET @temptablequery = 
'

CREATE TABLE _TempTimesheetReconResults  
(
	[Type] varchar(500),
	[Client] varchar(500), 
	[Project] varchar(500),
	[Line Status] varchar(500),
	[Staff Member] varchar(500),
	[Work Code] varchar(500),
	[Ticket No] varchar(500),
	[Comments] varchar(500),
	[Date] varchar(500),
	[Date Batched] varchar(500),
	[Doc] varchar(500), 
	[Doc No.] varchar(500),
	' + @temptablecols + '


)
'

SET @query = 
'
SELECT 
	[Type] ,
	[Client] , 
	[Project] ,
	[Line Status] ,
	[Staff Member] ,
	[Work Code] ,
	[Log/Ref] as [Ticket No] ,
	[Comments] ,
	[Date] ,
	[Date Batched] ,
	[Doc] , 
	[Doc No.] ,
	' + @selcols + '

FROM _TempTimesheetRecon
PIVOT 
(
	SUM([Hours/Qty])
	FOR [Billing Status] IN (' + @cols + ')
)P

GROUP BY
	[Type] ,
	[Client] , 
	[Project] ,
	[Line Status] ,
	[Staff Member] ,
	[Work Code] ,
	[Log/Ref] ,
	[Comments] ,
	[Date] ,
	[Date Batched] ,
	[Doc] , 
	[Doc No.] 
--ORDER BY RANK'

EXEC sp_Executesql @temptablequery
Insert Into _TempTimesheetReconResults
EXEC sp_Executesql @query

Insert Into _TempTimesheetReconResults ([Type],[Client],[Project],[Line Status],[Staff Member],[Work Code],[Ticket No],[Comments],[Date],[Date Batched])
Select
NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
UNION ALL
Select
NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
UNION ALL
Select
NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'TOTAL HOURS SPENT'

DECLARE @count int = 0
DECLARE @colcount int = (SELECT COUNT(COLUMN_NAME) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = '_TempTimesheetReconResults')
DECLARE @colname  NVARCHAR(MAX)
DECLARE @pos13name  NVARCHAR(MAX)

SET @pos13name = (SELECT COLUMN_NAME
			FROM INFORMATION_SCHEMA.COLUMNS
			WHERE TABLE_NAME = '_TempTimesheetReconResults'
			AND ORDINAL_POSITION = 13)

WHILE @count < @colcount
BEGIN
	SET @count = @count + 1
	IF @count > 12
		BEGIN
			SET @colname = (SELECT COLUMN_NAME
			FROM INFORMATION_SCHEMA.COLUMNS
			WHERE TABLE_NAME = '_TempTimesheetReconResults'
			  AND ORDINAL_POSITION = @count)

			SET @totalinserts = 
			'Insert Into _TempTimesheetReconResults ([Type],[Client],[Project],[Line Status],[Staff Member],[Work Code],[Ticket No],[Comments],[Date],[Date Batched],[' + @pos13name + '])
			Select
			NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,UPPER(''' + @colname + '''),SUM([' + @colname + '])
			FROM _TempTimesheetReconResults'

			EXEC sp_Executesql @totalinserts
			SET @totalinserts = ''
			SET @colname = ''
		END
END

Insert Into _TempTimesheetReconResults ([Type],[Client],[Project],[Line Status],[Staff Member],[Work Code],[Ticket No],[Comments],[Date],[Date Batched])
Select
NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'HOURS CARRIED OVER'
UNION ALL
Select
NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'BALANCE OF HOURS'


DECLARE @FinalSelect  NVARCHAR(MAX)

SET @FinalSelect = '
SELECT [Type],Client,Project,[Line Status],[Staff Member],[Work Code],[Ticket No],[Comments],[Date],[Date Batched], 
' + @cols + ',[Doc],[Doc No.]
FROM _TempTimesheetReconResults
'

EXEC sp_Executesql @FinalSelect
GO