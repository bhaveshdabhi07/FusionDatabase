SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





 CREATE View [dbo].[V_Module]  as 

SELECT   M.ModuleID,  M.ModuleName as [ModuleName],M.ModuleNotes, M.ProjectID, P.DivID, P.ProjectName,M.CalculatedHours,M.ActHours,
Convert(varchar,M.StartDate, 111) as [Start],  Convert(varchar,M.EndDate, 111) as [End], 
 convert(Varchar,isnull(Progress,0)) + '%' as [Progress],  Convert(varchar,round(isnull(EstHours,0),2)) as [EstimatedHours],
  convert(varchar,isnull(HoursCaptured,0)) as [CapturedHours],  convert(varchar,isnull(RoundedHours,0)) as [RoundedHours],
    convert(varchar,cast(isnull(AO.AvgOutput,0) as int)) + '%' as [AvgTimeEfficiency],   
    convert(varchar,Round(isnull(AO.AdjustedHours,0),2))  as [AdjustedHours], 
     Convert(Varchar,    CASE WHEN isnull(M.EstHours,0) = 0 THEN 0.00    ELSE Round((isnull(HoursCaptured,0) / isnull(M.EstHours,0)) * 100,2) END) + '%'  as [ActualPercUsed],
       Convert(Varchar,    CASE WHEN isnull(M.EstHours,0) = 0 THEN 0.00    ELSE Round((isnull(AO.AdjustedHours,0) / isnull(M.EstHours,0)) * 100,2) END) + '%'  as [AdjustedPercUsed]  
       FROM Modules M 
       
       Left join Projects p on  p.ProjectID = M.ProjectID
         
        LEFT JOIN (SELECT ModuleID, sum(cast(datediff(n, [Date], EndDate) as float) /60) as [HoursCaptured], sum(ceiling(cast(datediff(n, [Date], EndDate) as float) /60)) as [RoundedHours] FROM DevAppointment group by ModuleID) DA   ON M.ModuleID  = DA.ModuleID  
        --Average of staff efficiency and reduced hours 
         LEFT JOIN  (SELECT ModuleID, AVG(isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00)) as [AvgOutput], sum((isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00) /100) * (cast(datediff(n, [Date], EndDate) as float) /60)) as [AdjustedHours]  FROM DevAppointment DA   
          LEFT JOIN (SELECT UserID, StaffID FROM Users) U      ON DA.ForUserID = U.UserID    
          LEFT JOIN (SELECT StaffID, StaffRatePerc FROM Staff) S     ON U.StaffID = S.StaffID    Group By ModuleID    ) AO  ON M.ModuleID = AO.ModuleID     --Order by M.StartDate DESC,M.ModuleName




GO