SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE View [dbo].[vw_Timesheet_GroupBYModule] as


--DECLARE @UseStaff INT
--SET @UseStaff = (SELECT TOP 1 ISNULL(Selected,0) FROM CRMSetup WHERE Description = 'Print' AND Variable = 'StaffTimesheets')

SELECT 
                Company,
                CASE WHEN ISNULL([Project No.],'') = '' THEN NULL ELSE [Project No.] END as [Project No.],
                [Project Name],
                ModuleName as [Module Name],
                [Employee Number],
                [Division],
                [Hourly Rate],
                [Developer] As [User],
                CASE WHEN [Hours Rounded] = 0 THEN NULL ELSE [Hours Rounded] END AS [Hours Rounded],
                [Dev Rate(%)] as [Staff Rate(%)],
                [Staff Daily Rate],
                [Actual Hours],
                [Hours Captured],
                [Rate Amount],
                CASE WHEN [Total Cost to Company Rate] = '' THEN NULL ELSE 'R' + [Total Cost to Company Rate] END as [Total Cost to Company Rate],
                CASE WHEN [Total Rate] = '' THEN NULL ELSE 'R' + [Total Rate] END as [Total Rate],
                CASE WHEN [Fixed Rate] = '' THEN NULL ELSE 'R' + [Fixed Rate] END as [Fixed Rate],
                CASE WHEN [Total Rate Vs Cost to Company] = '' THEN NULL ELSE 'R' + [Total Rate Vs Cost to Company] END as [Total Rate Vs Cost to Company],
                CASE WHEN [Total Cost to Company Billable] = '' THEN NULL ELSE 'R' + [Total Cost to Company Billable] END as [Total Cost to Company Billable],
                CASE WHEN [Total Billable] = '' THEN NULL ELSE 'R' + [Total Billable] END as [Total Billable],
                CASE WHEN [Total Billable VS Total Cost to Company Billable] = '' THEN NULL ELSE 'R' + [Total Billable VS Total Cost to Company Billable] END as [Total Billable VS Total Cost to Company Billable]
FROM (

                SELECT DISTINCT  
                                users.userid,      
                                e.company as "Company",
                                CONVERT(VARCHAR, P.ProjectNum) as [Project No.],
                                p.projectname as "Project Name",
                                p.ServerName as [Fixed Rate],
                                m.ModuleName,
                                S.StaffNum as [Employee Number], 
                                L.Value as [Division],
                                CONVERT(VARCHAR, CAST(S.CosttoCompany as MONEY),1) as [Hourly Rate],
                                CONVERT(VARCHAR,CAST(ISNULL(S.ProvRate,0) as MONEY), 1) as [Staff Daily Rate],
                                CASE WHEN (SELECT TOP 1 ISNULL(Selected,0) FROM CRMSetup WHERE Description = 'Print' AND Variable = 'StaffTimesheets') = 1 THEN ISNULL(SS.Firstname,'') + ' ' + ISNULL(SS.Surname,'') ELSE ISNULL(users.FirstName,'') + ' ' + ISNULL(users.Surname,'') END as "Developer",
                                case when SUM(hoursdone) < 1 then 1 else Round(SUM(hoursdone),0)end as "Hours Rounded",
                                Convert(varchar,Cast(isnull(s.StaffRatePerc,0) as Money),1) as [Dev Rate(%)],  
                                Convert(varchar,Cast((isnull(s.StaffRatePerc,0) / 100) * SUM(isnull(hoursdone,0)) as money), 1) as [Actual Hours],  
                                SUM(isnull(hoursdone,0)) as "Hours Captured",
                                Convert(varchar,Cast(AVG(isnull(MR.RateAmount,0)) as Money),1) As [Rate Amount],

                                dbo.fnFormatNumber(SUM((isnull(hoursdone,0) * CASE WHEN ISNULL(s.CosttoCompany,0) = ISNULL(MRR.RateAmount,0) THEN ISNULL(s.CosttoCompany,0) ELSE ISNULL(MRR.RateAmount,0) END))) as "Total Cost to Company Rate",
                                dbo.fnFormatNumber(SUM((isnull(hoursdone,0) * isnull(MR.RateAmount,0)))) as "Total Rate",
                                CASE WHEN ISNULL(s.CosttoCompany,0) = ISNULL(MRR.RateAmount,0) THEN
                                                dbo.fnFormatNumber(((SUM(isnull(hoursdone,0)*isnull(MR.RateAmount,0)))-((SUM(isnull(hoursdone,0))*isnull(s.CosttoCompany,0)))))
                                ELSE
                                                dbo.fnFormatNumber(((SUM(isnull(hoursdone,0)*isnull(MR.RateAmount,0)))-((SUM(isnull(hoursdone,0))*isnull(MRR.RateAmount,0))))) 
                                END as "Total Rate Vs Cost to Company",                              
                                dbo.fnFormatNumber(SUM((isnull(s.StaffRatePerc,0)/100)*isnull(hoursdone,0) * CASE WHEN ISNULL(s.CosttoCompany,0) = ISNULL(MRR.RateAmount,0) THEN ISNULL(s.CosttoCompany,0) ELSE ISNULL(MRR.RateAmount,0) END)) as [Total Cost to Company Billable],
                                dbo.fnFormatNumber(SUM((isnull(s.StaffRatePerc,0)/100)*isnull(hoursdone,0)) * SUM(MR.RateAmount)) as [Total Billable],
                                dbo.fnFormatNumber(SUM((isnull(s.StaffRatePerc,0)/100)*isnull(hoursdone,0)) * SUM(MR.RateAmount) - SUM((isnull(s.StaffRatePerc,0)/100)*isnull(hoursdone,0)  * 
                                CASE WHEN ISNULL(s.CosttoCompany,0) = ISNULL(MRR.RateAmount,0) THEN ISNULL(s.CosttoCompany,0) ELSE ISNULL(MRR.RateAmount,0) END)) as [Total Billable VS Total Cost to Company Billable],
                                1 as Rank
                FROM timesheet t
                LEFT JOIN Devappointment dappt on dappt.DevApptID = t.DevApptID
                left join projects p on p.projectid = t.projectid 
                left join Modules M ON M.ModuleID = t.moduleid
                left join entity e on e.entityid = p.entityid
                left join entitycontact ec on ec.entitycontactid = p.entitycontactid
                left join modules on modules.moduleid = t.moduleid
                left join users on users.userid = t.developerid
                left join Staff S on S.StaffID = users.StaffID
                LEFT JOIN Staff SS ON SS.StaffID = t.DeveloperID
                LEFT JOIN Lookup L ON L.LookupID = S.DepartmentID    
                LEFT JOIN (
                                SELECT ModuleID, ConsultantID, ProjectID, RateAmount FROM ratecardamount
                                WHERE ISNULL(IsCostToCompany,0) = 0
                ) MR ON MR.ModuleID = ISNULL(modules.ModuleID,0) and MR.ConsultantID =S.staffID AND p.ProjectID = MR.ProjectID
                LEFT JOIN (
                                SELECT ModuleID, ConsultantID, ProjectID, RateAmount FROM ratecardamount
                                WHERE ISNULL(IsCostToCompany,0) = 1
                ) MRR ON MRR.ModuleID = ISNULL(modules.ModuleID,0) and MRR.ConsultantID =S.staffID AND p.ProjectID = MRR.ProjectID
                --{where}
                GROUP BY Users.UserID, e.Company, p.ProjectNum, p.ProjectName, M.ModuleName, Users.FirstName, users.Surname, SS.Firstname, SS.Surname, s.StaffRatePerc, t.DeveloperID,
                                s.CosttoCompany, MRR.RateAmount,S.StaffNum, L.Value, S.ProvRate,p.ServerName
               

) X
WHERE Company IS NOT NULL AND userid IS NOT NULL

Group By ModuleName,
[Employee Number],
                [Division],
                [Hourly Rate],
                [Developer],
                [Hours Rounded] ,
                [Dev Rate(%)],
                [Staff Daily Rate],
                [Actual Hours],
                [Hours Captured],
                [Rate Amount],
                 [Rate Amount],
                CASE WHEN [Total Cost to Company Rate] = '' THEN NULL ELSE 'R' + [Total Cost to Company Rate] END ,
                CASE WHEN [Total Rate] = '' THEN NULL ELSE 'R' + [Total Rate] END ,
                CASE WHEN [Fixed Rate] = '' THEN NULL ELSE 'R' + [Fixed Rate] END ,
                CASE WHEN [Total Rate Vs Cost to Company] = '' THEN NULL ELSE 'R' + [Total Rate Vs Cost to Company] END  ,
                CASE WHEN [Total Cost to Company Billable] = '' THEN NULL ELSE 'R' + [Total Cost to Company Billable] END ,
                CASE WHEN [Total Billable] = '' THEN NULL ELSE 'R' + [Total Billable] END  ,
                CASE WHEN [Total Billable VS Total Cost to Company Billable] = '' THEN NULL ELSE 'R' + [Total Billable VS Total Cost to Company Billable] END,
				  Company,
                CASE WHEN ISNULL([Project No.],'') = '' THEN NULL ELSE [Project No.] END ,
                [Project Name]
GO