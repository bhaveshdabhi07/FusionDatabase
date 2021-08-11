SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Job_Image_Insert] (
@JobID as bigint,
@JobCode varchar(300),
--@JobStatus varchar(300),
@JobStatusID INT,
@ImageName varchar(300), 
@Path varchar(300), 
@Notes VARCHAR(2000)
)
AS
/***************************************************************************
Created by : Dylan Auton
Created date : 2018/11/13
Last modified by : Ansari Saud
Last modified : 2018/11/27
***************************************************************************/
DECLARE @DateNow as DateTime
SET @DateNow = GETDATE()


INSERT INTO entitydocument (EntityID,[Name],[Path],ProjectID,DateLinked)
SELECT 
P.EntityID,
ISNULL(@ImageName,''),
ISNULL(@Path,''),
P.ProjectID,
@DateNow
FROM Projects P
LEFT JOIN entitydocument ED
ON ED.ProjectID = P.ProjectID
AND ED.Name = ISNULL(@ImageName,'')
AND ED.Path = ISNULL(@Path,'')
WHERE P.ProjectID = @JobID 
AND isJob = 1
AND ED.EntityDocumentID IS NULL
AND ISNULL(@ImageName,'') <> ''
AND ISNULL(@Path,'') <> ''


UPDATE Projects 
SET ProjectStateID = @JobStatusID ,
CompletionNotes = @Notes 
--(SELECT TOP 1 LookupID FROM Lookup WHERE Class LIKE 'ProjectState' AND Value LIKE @JobStatus) 
WHERE ProjectID = @JobID AND isJob = 1 
--AND ISNULL(@JobStatus,'') <> ''

--UPDATE Projects SET CompletionNotes = @Notes 
--WHERE 
----ISNULL(@Notes,'') <> '' AND 
--ProjectID = @JobID 

SELECT @JobID as [DocID]
GO