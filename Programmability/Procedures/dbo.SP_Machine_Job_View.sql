SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Machine_Job_View] (
@Start int,
@Length int,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@MachineID Int
)
AS
/***************************************************************************
Created By		: Freddy Schlechter
Created Date		: 21/05/2019
Modified By		: Hashir
Modified Date		: 07/03/2025
Reason          : Fixed the issue of Machine Job not pulling in DEV
***************************************************************************/

Declare @RowCount int

IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #TEMP;

--temp table to store pre filtered data
CREATE TABLE #TEMP 
(     
       [RowNumber] INT,
       [RowCount] INT,
       JobID INT,
       JobName VARCHAR(4000),
       JobCode VARCHAR(4000),
       JobStatusID Int,
       JobStatus VARCHAR(4000),
       JobDescription VARCHAR(4000),
       DueDate Datetime,
       JobManager VARCHAR(4000),
       TechIDS VARCHAR(4000),
       Technicians VARCHAR(4000),
	   TechnicianWithImages nvarchar(max),
       Company VARCHAR(4000),
       Email VARCHAR(4000),
       JobType VARCHAR(4000),
       JobSubType VARCHAR(4000),
       EntityContacts VARCHAR(4000),
       DateCreated Datetime,
       CompletionNotes VARCHAR(4000),
       DateStart Datetime,
       DateEnd Datetime,
	   SupplierID INT,
	   Supplier VARCHAR(4000),
	   AssetName VARCHAR(4000),
	   VehicleName VARCHAR(4000),
	   InvoiceEntity VARCHAR(4000),
	   ClientPO Nvarchar(4000),
	   EntityID int,
	   Division VARCHAR(4000),
	   QuoteNo bigint,
	   QuoteDescription NVARCHAR(MAX),
	   JobMachineStatus VARCHAR(4000),
	   JobMachineStatusColor VARCHAR(4000),
)

INSERT INTO #TEMP
SELECT
       NULL,
       NULL,
       V.JobID,
       ISNULL(V.ProjectName,'') as JobName,
       V.JobCode,
       V.JobStatusID,
       V.JobStatus,
       CAST(ISNULL(V.Description, '') AS VARCHAR(4000))  as JobDescription,
       V.DueDate,
       V.JobManager,
       V.TechnicianIDS as TechIDS,
       V.JobTechnicians as Technicians,
	   STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+s.StaffPicture AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
		join Staff s
		ON jt.StaffID = s.StaffID
         WHERE ProjectID = V.JobID AND jt.IsTechnician=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as TechnicianWithImages,
       V.Company,
       V.Email,
       V.JobType,
       V.JobSubType,
       V.EntityContacts,
       V.DateCreated,
       V.CompletionNotes,
       V.DateStart,
       V.DateEnd,
	   V.SupplierID,
	   V.Supplier,
	   V.AssetName,
	   V.VehicleName,
	   V.InvoiceEntity,
	   V.ClientPO,
	   V.EntityID,
		l.Value as Division,
	   cem.DocID as QuoteNo,
	   ISNULL(cem.Descr,'') as QuoteDescription,
	   jm.Value as JobMachineStatus,
	   ISNULL(JM.Colour,'#000000') AS JobMachineStatusColor
from JobMachine JS
JOIN V_JOB_LIST V ON JS.JOBID = V.JobID
left join COST_ESTIMATE_MASTER cem on V.JobID = cem.ProjectID
left join Lookup l on V.DivID = l.LookupID
left join Lookup jm on JS.JobMachineStatusID = jm.LookupID
where
JS.MachineID=@MachineID


SET @RowCount = (SELECT count(*) FROM #TEMP)

UPDATE #Temp Set [Rowcount] = @RowCount

DECLARE @DynamicSQL AS NVARCHAR (1000)
DECLARE @Colname AS VARCHAR(100)

SET @Colname =
CASE ISNULL(@SortBy,0)
                     WHEN 1 THEN 'JobID'
                     WHEN 2 THEN 'JobCode'
                     WHEN 3 THEN 'Company '
                     WHEN 4 THEN 'JobStatus'
                     WHEN 5 THEN 'Description'
                     WHEN 6 THEN 'JobType'
                     WHEN 7 THEN 'JobManager'
                     WHEN 8 THEN 'Technicians'
                     WHEN 9 THEN 'DueDate'
                     WHEN 10 THEN 'EntityContacts'
                     WHEN 11 THEN 'DateCreated'
                     WHEN 12 THEN 'CompletionNotes'
                     WHEN 13 THEN 'DateStart'
                     WHEN 14 THEN 'JobSubType'
                     WHEN 15 THEN 'JobName'
					 WHEN 16 THEN 'Supplier'
                     WHEN 17 THEN 'AssetName'
                     WHEN 18 THEN 'VehicleName'
                     WHEN 19 THEN 'InvoiceEntity'
					 WHEN 20 THEN 'ClientPO'
					 WHEN 21 THEN 'Division'
					 WHEN 22 THEN 'QuoteNo'
					 WHEN 23 THEN 'QuoteDescription'
					 WHEN 24 THEN 'JobMachineStatus'
                     WHEN 0 THEN 'JobID' END

SET @DynamicSQL = 'UPDATE #TEMP SET [RowNumber] = R FROM(SELECT JOBID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortOrder,'desc') + ') AS R FROM #TEMP) AS A WHERE A.JobID = #TEMP.JobID'

EXEC sp_executesql @DynamicSQL

SELECT * FROM #Temp
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))
ORDER BY [RowNumber]

DROP TABLE #TEMP
GO