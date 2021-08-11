SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[TimesheetBillingDetails]

@sdate datetime,
@Edate datetime,
@Client int = null
As

BEGIN

SELECT
P.ProjectID,
LD.Value as Division,
E.Company as Client,
isnull(P.ProjectNum, convert(varchar,P.ProjectID)) as ProjectNo,
P.ProjectName as [Project],
--sum(CASE WHEN isnull(TB.ISComplete,0) = 0 AND TB.TimesheetDate >= '{fromdate}'  THEN  isnull(TotalHours ,0) ELSE 0 END) as [Authorised Hrs],
round((isnull(TUA.[Not Authorised],0)),2) as NotAuthorised,
round(sum(CASE WHEN isnull(TB.ISComplete,0) = 0  THEN  CASE WHEN isnull(LineStatusID,0) = 1 THEN isnull(TotalHours ,0) ELSE 0 END ELSE 0 END),2) as OkHrs,
round(sum(CASE WHEN isnull(TB.ISComplete,0) = 0  THEN  CASE WHEN isnull(LineStatusID,0) = 2 THEN isnull(TotalHours ,0) ELSE 0 END ELSE 0 END),2) as OnHoldHrs,
round(sum(CASE WHEN isnull(TB.ISComplete,0) = 0  THEN  CASE WHEN isnull(LineStatusID,0) = 3 THEN isnull(TotalHours ,0) ELSE 0 END ELSE 0 END),2) as ErrorHrs,
round(sum(CASE WHEN isnull(TB.ISComplete,0) = 0  THEN  CASE WHEN isnull(LineStatusID,0) = 4 THEN isnull(TotalHours ,0) ELSE 0 END ELSE 0 END),2) as MovedHrs,
round(sum(CASE WHEN isnull(TB.ISComplete,0) = 0  THEN  CASE WHEN isnull(LineStatusID,0) = 5 THEN isnull(TotalHours ,0) ELSE 0 END ELSE 0 END),2) as EarnedValueHrs,
round(sum(CASE WHEN isnull(TB.ISComplete,0) = 1 AND TB.DateCompleted >= @sdate THEN isnull(TotalHours ,0) ELSE 0 END),2) as InvoicedHrs
FROM Projects P
JOIN (SELECT ProjectID, sum(isnull(HoursDone,0)) as [Not Authorised],@sdate as [Timesheetdate] FROM Timesheet where timesheetid not in (SELECT TimesheetID FROM TimesheetBilling) AND Timesheetdate between @sdate and @Edate  Group By ProjectID ) TUA
ON P.ProjectID = TUA.ProjectID
LEFT JOIN (SELECT EntityID, Accountnum, Company FROM Entity) E
ON P.EntityID = E.EntityID
LEFT JOIN (SELECT LookupID , Value FROM Lookup) LD
ON P.DivID = LD.LookupID
LEFT JOIN (SELECT ProjectID, TotalHours,BillingStatusID,LineStatusID, TimesheetDate, ISComplete,DateCompleted, ModuleID,ClientRef, OverrideRate,UserID  FROM TimesheetBilling TB  ) TB
ON P.ProjectID = TB.ProjectID
LEFT JOIN (SELECT ModuleID, ModuleName FROM Modules) M
ON TB.ModuleID  = M. ModuleID
LEFT JOIN (SELECT StaffID, UserID FROM Users) U
ON TB.UserID = U.UserID
LEFT JOIN (SELECT ModuleID, ConsultantID, ProjectID, max(RateAmount) as [RateAmount] FROM RateCardAmount WHERE isnull(isCostToCompany,0) = 0 GROUP BY ModuleID, ConsultantID, ProjectID) RCA
ON TB.ProjectID = RCA.ProjectID AND  (TB.ModuleID = RCA.ModuleID ) AND U.StaffID = RCA.ConsultantID
WHERE (E.EntityID = @Client OR 0 = @Client)
--{where}
GROUP BY
P.ProjectID, LD.Value,E.Company,isnull(P.ProjectNum, convert(varchar,P.ProjectID)),P.ProjectName,[Not Authorised]
--{having}
ORDER BY LD.Value, Client, Project

END
GO