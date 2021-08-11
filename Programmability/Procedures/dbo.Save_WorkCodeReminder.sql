SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[Save_WorkCodeReminder]
(

@sendto varchar(4000) = '',
@sentfrom varchar(4000) = '',
@messagesubject varchar(8000) = '',
@messagebody varchar(max) = ''
)
AS
/*
Created by        : Arvind Tiwari
Created date      : 30/07/2021 */


INSERT INTO dbo.Messaging (SendEmail, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated, CreatedByUserID, FromDocID, FromDocType)

SELECT  1,  @sendto, @sentfrom, @messagesubject, @messagebody, getdate(), T.DeveloperID, T.TimesheetID,'TimeSheet'
FROM Timesheet T
LEFT JOIN Projects P ON T.ProjectID=P.ProjectID
LEFT JOIN Modules M On P.ProjectID=M.ProjectID AND T.ModuleID= M.ModuleID
LEFT JOIN Users U ON U.UserID = T.DeveloperID
LEFT JOIN (
SELECT TS.TimesheetID, TS.DeveloperID, TS.ProjectID, TS.HoursDone
FROM Timesheet TS
LEFT JOIN Projects PR ON TS.ProjectID=PR.ProjectID
LEFT JOIN Modules ML On PR.ProjectID=ML.ProjectID AND TS.ModuleID= ML.ModuleID
WHERE ML.ModuleName='Prelim'
) A ON A.ProjectID = T.ProjectID AND A.DeveloperID=T.DeveloperID
WHERE IsNull(Datediff(d, T.TimesheetDate, Getdate()),0) > 5
AND M.ModuleName='Meeting'
AND IsNull(T.HoursDone ,0) <> 0
AND A.TimesheetID IS NULL
--AND P.DateStart > =''
GO