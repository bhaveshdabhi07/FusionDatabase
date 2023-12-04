SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   VIEW [dbo].[V_OnlineActivityReport] 
as
SELECT DISTINCT 
                         TOP (100) PERCENT A_1.[key],A_1.DivID, LD.Value AS Division,  A_1.DateCreated  as DateCreated , A_1.Type, A_1.SubType,A_1.SubSubType, A_1.Description, A_1.Subject, CASE WHEN A_1.AssignedTo < 0 THEN CONVERT(varchar, abs(A_1.AssignedTo)) 
                         + ' Assignees' ELSE U_1.Assignee END AS Assignee, CONVERT(varchar, A_1.Date, 103) AS [Next Date], A_1.Status, A_1.[Created By], A_1.EntityID, A_1.EntityContactID, CONVERT(varchar, A_1.EntityContactIDStr) AS EntityContactIDStr, A_1.Perc, A_1.ID, A_1.StartDate, 
                         A_1.EndDate, A_1.AssignedTo, LeadName, DealName, A_1.CreatedBy, S_1.JobDepartment,
						 S_1.StaffPicture as StaffImage,
						 U_1.Firstname,
						 U_1.Surname,
						 A_1.ContIDStr,
						 A_1.DateModified,
						 A_1.Company as ClientName,
						 A_1.EntityContactIDStr as ContactName,
						 A_1.Date AS [DateNext],
						 A_1.MachineDetails

FROM            (
						SELECT        
						CONVERT(varchar, A.ActivityID) + '##Action' AS [key], 
						A.AddedByID AS CreatedBy, 
						A.EntityID,
						E.Company, 
						A.EntityContactID, 
						EC.FirstName + ' ' + EC.Surname AS EntityContactIDStr, 
						'Action' AS Type, 
						L.Value AS SubType,
						'' AS SubSubType, 
						ISNULL(A.UserID,A.AddedByID) AS AssignedTo, 
                        A.Comments AS Description, '' AS Subject, A.DateAdded AS DateCreated, A.DateAction AS Date, LO.Value AS Status, A.DivID, U.FirstName + ' ' + U.Surname AS [Created By], A.AssessmentID, 
                                                    (CASE WHEN (select [Value] from Lookup where Class = 'ActOutcome' and LookupID = A.ActivityOutcomeID) like '%complete%' THEN '100' ELSE '0' END) AS Perc, A.ActivityID AS ID, A.DateAction AS StartDate, A.DateNextAction AS EndDate
													,ISNULL(lead.LeadName,'') as LeadName,ISNULL(deal.LeadName,'') as DealName, Convert(varchar,A.EntityContactID) as ContIDStr,
													 A.LastModifiedDate AS DateModified,ISNULL(md.Serialno,'') + ' - ' + ISNULL(md.MachineDescription,'') as MachineDetails
                          FROM            dbo.Activity AS A LEFT OUTER JOIN
							 dbo.Entity AS E ON A.EntityID = E.EntityID LEFT OUTER JOIN
							  dbo.EntityContact AS EC ON A.EntityContactID = EC.EntityContactID LEFT OUTER JOIN
                                                    dbo.Lookup AS L ON A.ActivityTypeID = L.LookupID LEFT OUTER JOIN
                                                    dbo.Lookup AS LO ON A.ActivityOutcomeID = LO.LookupID LEFT OUTER JOIN
                                                        (SELECT        UserID, FirstName, Surname
                                                          FROM            dbo.Users) AS U ON U.UserID = A.AddedByID
						 LEFt JOIn dbo.LeadDetails AS lead on A.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
							LEFt JOIn dbo.LeadDetails AS deal on A.DealID = deal.LeadID OR (A.LeadID = deal.LeadID AND deal.isDeal = 1)
							LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Action') tl on A.ActivityID = tl.NewDocID
							LEFt join MachineDetails md on tl.OriginDocID = md.MachineConfigID 
                          
						  UNION ALL
                          
						  SELECT        
						  CONVERT(varchar, CL.CallLogID) + '##' + CASE isnull(AdvCall, 0) WHEN 0 THEN 'Call' ELSE 'AdvancedCall' END AS [key], 
						  CL.CallCreatorID, 
						  EC.EntityID,
						  E.Company, 
						  CL.EntityContactID, 
						  EC.FirstName + ' ' + EC.Surname AS EntityContactIDStr, 
						  CASE isnull(AdvCall, 0) 
                          WHEN 0 THEN 'Call' ELSE 'Advanced Call' END AS Expr1, 
						  L.Value AS SubType, 
						  L1.Value AS SubSubType, 
						  CL.UserID, 
						  CL.CallDescription, 
						  CL.CallSubject AS Subject, 
						  CL.CallDate as DateCreated, 
						  CL.CallDate, 
												   (CASE WHEN CL.isComplete = 1 THEN 'COMPLETED' ELSE 'OPEN' END)
												    AS Expr3, 
						  CL.DivID, 
                          U_6.FirstName + ' ' + U_6.Surname AS [Created BY], CL.AssessmentID, (CASE WHEN CL.isComplete = 1 THEN '100' ELSE '0' END) AS Perc, CL.CallLogID AS ID, CL.CallDate AS StartDate, CL.Enddate AS EndDate
												   ,ISNULL(lead.LeadName,'') as LeadName,ISNULL(deal.LeadName,'') as DealName, Convert(varchar,CL.EntityContactID) as ContIDStr,
												    null AS DateModified,ISNULL(md.Serialno,'') + ' - ' + ISNULL(md.MachineDescription,'') as MachineDetails
                          FROM            dbo.CallLog AS CL 
						  LEFT OUTER JOIN (SELECT        EntityContactID, EntityID,FirstName,Surname
                                                         FROM            dbo.EntityContact) AS EC ON CL.EntityContactID = EC.EntityContactID 
								LEFT OUTER JOIN	Entity AS E ON EC.EntityID = E.EntityID 
						LEFT OUTER JOIN dbo.Lookup AS L ON CL.CallTypeID = L.LookupID
						LEFT OUTER JOIN dbo.LinkLookup AS L1 ON CL.CallSubTypeID = L1.LinkLookupID
						LEFT OUTER JOIN dbo.Lookup AS LO ON CL.BusResID = LO.LookupID 
						LEFT OUTER JOIN (SELECT        UserID, FirstName, Surname
                                                         FROM            dbo.Users AS Users_8) AS U_6 ON U_6.UserID = CL.CallCreatorID
						 LEFt JOIn dbo.LeadDetails AS lead on CL.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
						  LEFt JOIn dbo.LeadDetails AS deal on CL.DealID = deal.LeadID OR (CL.LeadID = deal.LeadID AND deal.isDeal = 1)
						  LEFt JOIn (select * from TimelineLink where NewDoc = 'Calllog') tl on CL.CallLogID = tl.NewDocID
						  LEFt join MachineDetails md on tl.OriginDocID = md.MachineConfigID 
                          
						  UNION ALL
                          
						  SELECT        
						  CONVERT(varchar, A.AppointmentID) + '##Appointment' AS [key], 
						  A.CreateUserID, 
						  ISNULL(A.EntityID, 0) AS Expr4 
							,E.Company
							, null AS EntityContactID 
							, STUFF((
								SELECT DISTINCT ', ' + enc.FirstName + ' ' + enc.Surname
								FROM dbo.AppointmentContacts md
								left join dbo.EntityContact enc on enc.EntityContactID = md.EntityContactID
								WHERE md.apptID = A.AppointmentID 
								FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS 'EntityContactIDStr'
							,'Appointment' AS Expr1, 
                                                   CONVERT(nvarchar, L.Value) AS Expr5, 
												   '' AS SubSubType,
												   CONVERT(nvarchar, A.ForUserID) AS Asignee, A.Notes, A.Subject, A.CreatedDate as DateCreated, A.Date,
												   (CASE WHEN A.Cancelled = 1 THEN 'CANCELLED'
														 WHEN A.NotHeld = 1 THEN 'NOTHELD'
														 WHEN [EndDate] < getdate() THEN 'COMPLETED'
														 ELSE 'OPEN' END) AS Expr3, CONVERT(nvarchar, U_5.DefaultdivisionID) AS Expr6, 
                                                  UN.FirstName + ' ' + UN.Surname AS [Created By], (CASE WHEN (A.NotHeld is null OR A.NotHeld = 0) AND ([EndDate] < getdate() OR A.Cancelled = 1) THEN '100' ELSE '0' END)  AS Expr7, (CASE WHEN (A.NotHeld is null OR A.NotHeld = 0) AND ([EndDate] < getdate() OR A.Cancelled = 1) THEN '100' ELSE '0' END) AS Perc, A.AppointmentID AS ID, A.Date AS StartDate, A.EndDate
												  ,ISNULL(lead.LeadName,'') as LeadName,ISNULL(deal.LeadName,'') as DealName, 
												  STUFF((
								SELECT DISTINCT ',' + Convert(varchar,md.EntityContactID)
								FROM dbo.AppointmentContacts md
								WHERE md.apptID = A.AppointmentID 
								FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') as ContIDStr,
								 null AS DateModified,ISNULL(md.Serialno,'') + ' - ' + ISNULL(md.MachineDescription,'') as MachineDetails
                          FROM            dbo.Appointment AS A 
						  LEFT OUTER JOIN	Entity AS E ON A.EntityID = E.EntityID 
						  LEFT OUTER JOIN dbo.Lookup AS L ON A.ClientRelID = L.LookupID 
						  LEFT OUTER JOIN (SELECT        UserID, DefaultdivisionID
                                                         FROM            dbo.Users AS Users_7) AS U_5 ON A.ForUserID = U_5.UserID 
						  -- LEFT OUTER JOIN (SELECT EntityContactID, apptID FROM dbo.AppointmentContacts) AS apc ON apc.apptID = A.AppointmentID 
						  LEFT OUTER JOIN (SELECT        UserID, FirstName, Surname
                                                         FROM            dbo.Users AS Users_6) AS UN ON UN.UserID = A.CreateUserID
						 LEFt JOIn dbo.LeadDetails AS lead on A.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
						  LEFt JOIn dbo.LeadDetails AS deal on A.DealID = deal.LeadID OR (A.LeadID = deal.LeadID AND deal.isDeal = 1)
						  LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Appointment') tl on A.AppointmentID = tl.NewDocID
						  LEFt join MachineDetails md on tl.OriginDocID = md.MachineConfigID 
                          
						  UNION ALL
                          
						  SELECT        CONVERT(varchar, T.TaskReminderID) + '##Task' AS [key], 
						  T.createbyID, 
						  EC_2.EntityID,
						  E.Company, 
						  T.EntityContactID,
						  EC_2.FirstName + ' ' + EC_2.Surname AS EntityContactIDStr, 
						  'Task' AS Expr1, 
						  '' AS Expr2, 
						  '' AS SubSubType,
						  ISNULL(DT2.DeveloperID, - (1 * DT1.NoOfAssignees)) AS Expr3,
                           T.TaskName, '' AS Expr4, T.TaskDate as DateCreated, T.TaskDate, CONVERT(varchar, ISNULL(T.PercentageID, 0)) + '% completed' AS Perc, T.DivID, U_4.FirstName + ' ' + U_4.Surname AS [Created By], 
                                                   T.AssessmentID, '' AS Expr6, '' AS ID, T.TaskDate AS StartDate, T.DateCompleted AS EndDate
												   ,'' as LeadName, '' as DealName, Convert(varchar, T.EntityContactID) as ContIDStr,
												    null AS DateModified,null as MachineDetails
                          FROM            dbo.TaskReminder AS T LEFT OUTER JOIN
                                                       (SELECT        EntityContactID, EntityID,FirstName,Surname
                                                         FROM            dbo.EntityContact AS EntityContact_2) AS EC_2 ON T.EntityContactID = EC_2.EntityContactID LEFT OUTER JOIN
														 Entity AS E ON EC_2.EntityID = E.EntityID  LEFT OUTER JOIN
                                                       (SELECT        TaskReminderID, COUNT(DeveloperID) AS NoOfAssignees
                                                         FROM            dbo.DeveloperTasks
                                                         GROUP BY TaskReminderID
                                                         HAVING         (COUNT(DeveloperID) > 1)) AS DT1 ON T.TaskReminderID = DT1.TaskReminderID LEFT OUTER JOIN
                                                       (SELECT        TaskReminderID, DeveloperID
                                                         FROM            dbo.DeveloperTasks AS DeveloperTasks_1) AS DT2 ON T.TaskReminderID = DT2.TaskReminderID AND DT1.TaskReminderID IS NULL LEFT OUTER JOIN
                                                       (SELECT        UserID, FirstName, Surname
                                                         FROM            dbo.Users AS Users_5) AS U_4 ON U_4.UserID = T.createbyID
                          
						  UNION ALL
                          
						  SELECT        
						  CONVERT(varchar, A.Actionid) + '##SubTask' AS [key], 
						  T.createbyID, 
						  EC_1.EntityID,
						  E.Company, 
						  T.EntityContactID, 
						  EC_1.FirstName + ' ' + EC_1.Surname AS EntityContactIDStr, 
						  'Sub Task' AS Expr1, 
						  L.Value, 
						  '' AS SubSubType,
						  A.AssignedTo, A.comments, NULL AS Expr2, T.TaskDate as DateCreated, 
                                                   A.nextactiondate, CONVERT(varchar, ISNULL(A.PercentageID, 0)) + '% completed' AS Perc, T.DivID, '' AS [Created By], T.AssessmentID, '' AS Expr4, '' AS ID, T.TaskDate AS StartDate, 
                                                   T.DateCompleted AS EndDate
												   ,'' as LeadName, '' as DealName, Convert(varchar,T.EntityContactID) as ContIDStr,
												    null AS DateModified,null as MachineDetails
                          FROM            dbo.Actions AS A LEFT OUTER JOIN
                                                   dbo.TaskReminder AS T ON A.taskreminderid = T.TaskReminderID LEFT OUTER JOIN
                                                       (SELECT        EntityContactID, EntityID,FirstName,Surname
                                                         FROM            dbo.EntityContact AS EntityContact_1) AS EC_1 ON T.EntityContactID = EC_1.EntityContactID LEFT OUTER JOIN
														 Entity AS E ON EC_1.EntityID = E.EntityID  LEFT OUTER JOIN
                                                   dbo.Lookup AS L ON A.bittypeID = L.LookupID
                          
						  UNION ALL
                          
						  SELECT        
						  CONVERT(varchar, T.ticketID) + '##Ticket' AS [key], 
						  T.LogByID, 
						  T.EntityID,
						  E.Company, 
						  TC.EntitycontactID,
						   STUFF((
								SELECT DISTINCT ', ' + enc.FirstName + ' ' + enc.Surname
								FROM dbo.TicketContacts tc
								left join dbo.EntityContact enc on enc.EntityContactID = tc.EntityContactID
								WHERE tc.TicketID = T.ticketID 
								FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS EntityContactIDStr,
						       'Ticket' AS Expr1, 
							   L.Value, 
							   '' AS SubSubType,
							   ISNULL(T.userID,T.LogByID) as [UserID], T.tMessage, '' AS Expr2,T.DateCaptured as DateCreated, 
                                                   T.DateCaptured AS Expr3, L_1.TicketStatus, T.DivID, U_3.FirstName + ' ' + U_3.Surname AS [Created By], T.AssessmentID, ISNULL(T.percentageComplete, 0) AS Perc, T.ticketID AS ID, 
                                                   T.DateCaptured AS StartDate, T.ReminderDateTime AS EndDate
												   ,'' as LeadName, '' as DealName,Convert(varchar,TC.EntityContactID) as ContIDStr,
												    T.LastModifiedDate AS DateModified,null as MachineDetails
                          FROM            dbo.Tickets AS T LEFT OUTER JOIN
							 Entity AS E ON T.EntityID = E.EntityID  LEFT OUTER JOIN
                                                       (SELECT        MAX(EntityContactID) AS EntitycontactID, TicketID
                                                         FROM            dbo.TicketContacts
                                                         GROUP BY TicketID) AS TC ON T.ticketID = TC.TicketID LEFT OUTER JOIN
                                                       (SELECT        UserID, FirstName, Surname
                                                         FROM            dbo.Users AS Users_4) AS U_3 ON U_3.UserID = T.userID LEFT OUTER JOIN
                                                       (SELECT        LookupID, Value AS TicketStatus
                                                         FROM            dbo.Lookup) AS L_1 ON L_1.LookupID = T.tStatus LEFT OUTER JOIN
                                                   dbo.Lookup AS L ON L.LookupID = T.TicketType
                          
						  UNION ALL
                          
						  SELECT        
						  CONVERT(varchar, N.NoteID) + '##Note' AS [key], 
						  N.createbyid, 
						  N.EntityID,
						  E.Company, 
						  ISNULL(N.EntityContactID, 0) AS EntitiyContactID, 
						  EC.FirstName + ' ' + EC.Surname AS EntityContactIDStr, 
						  'Note' AS Expr1, 
						  L_1_1.Lookup, 
						  L_1_2.LinkLookup AS SubSubType,
						  U_3_1.UserID, N.Description, 
                                                   N.Subject AS Expr2,N.Date as DateCreated, N.Date AS Expr4, 
												     (CASE WHEN N.isComplete = 1 THEN 'COMPLETED' ELSE 'OPEN' END)
												    AS Expr5, N.DivID, U_3_1.FirstName + ' ' + U_3_1.Surname AS [Created By], ISNULL(N.AssessmentID, 0) 
                                                   AS 'AssessmentID', (CASE WHEN N.isComplete = 1 THEN '100' ELSE '0' END) AS Perc, N.NoteID AS ID, N.Date AS StartDate, N.Date AS EndDate
												   ,ISNULL(lead.LeadName,'') as LeadName,ISNULL(deal.LeadName,'') as DealName, Convert(varchar,N.EntityContactID) as ContIDStr,
												    null AS DateModified,ISNULL(md.Serialno,'') + ' - ' + ISNULL(md.MachineDescription,'') as MachineDetails
                          FROM            dbo.Notes AS N 
						    LEFT OUTER JOIN Entity AS E ON N.EntityID = E.EntityID
							LEFT OUTER JOIN EntityContact AS EC ON N.EntityContactID = EC.EntityContactID
						  LEFT OUTER JOIN (SELECT        UserID, FirstName, Surname
                                                         FROM            dbo.Users AS Users_4) AS U_3_1 ON U_3_1.UserID = N.createbyid 
						  LEFT OUTER JOIN (SELECT        LookupID, Value AS Lookup
                                                         FROM            dbo.Lookup AS Lookup_1) AS L_1_1 ON L_1_1.LookupID = N.NoteTypeID
						LEFT OUTER JOIN (SELECT        LinkLookupID, Value AS LinkLookup
                                                         FROM            dbo.LinkLookup AS Lookup_1) AS L_1_2 ON L_1_2.LinkLookupID = N.NoteSubTypeID
						 LEFt JOIn dbo.LeadDetails AS lead on N.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
						  LEFt JOIn dbo.LeadDetails AS deal on N.DealID = deal.LeadID OR (N.LeadID = deal.LeadID AND deal.isDeal = 1)
						  LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Note' AND OriginDoc = 'Machine') tl on N.NoteID = tl.NewDocID
						  LEFt join MachineDetails md on tl.OriginDocID = md.MachineConfigID 
                          
						  UNION ALL
                          SELECT        
						  CONVERT(varchar, P.ProjectID) + '##Job' AS [key], 
						  P.ProjectManagerID, 
						  P.EntityID,
						  E.Company, 
						  P.EntityContactID, 
						 						   STUFF((
								SELECT DISTINCT ', ' + enc.FirstName + ' ' + enc.Surname
								FROM dbo.ProjContacts pc
								left join dbo.EntityContact enc on enc.EntityContactID = pc.EntityContactID
								WHERE pc.ProjectID = P.ProjectID 
								FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS EntityContactIDStr,
								 'Job' AS Expr1, 
								 ISNULL(L.Value, '') AS Expr4,
								 '' AS SubSubType,
						   (select TOP 1 UserID from JobTechnician where ProjectID = P.ProjectID),
						    P.ProjectNotes, P.ProjectName, P.DateAdded as DateCreated, P.DateAdded AS Expr2, LS.Value AS Expr3, P.DivID, UD.FirstName +' '+UD.Surname AS [Created By], P.AssessmentID, '0' AS Perc, P.ProjectID AS ID, P.DateStart AS StartDate, P.DateEnd
												   ,'' as LeadName, '' as DealName,Convert(varchar, P.EntityContactID) as ContIDStr,
												    P.DateModified AS DateModified,null as MachineDetails
                          FROM            dbo.Projects AS P 
						   LEFT OUTER JOIN Entity AS E ON P.EntityID = E.EntityID
						  LEFT OUTER JOIN dbo.Lookup AS L ON P.ProjectTypeID = L.LookupID  
						  LEFT OUTER JOIN dbo.Lookup AS LS ON P.ProjectStateID = LS.LookupID 
						  LEFT OUTER JOIN (SELECT      UserID, DefaultdivisionID,FirstName,Surname
                                                         FROM            dbo.Users AS Users_2) AS UD ON P.CreatedBy = UD.UserID														 
                          WHERE        (ISNULL(P.isJob, 0) = 1)

						UNION ALL

						SELECT 
						CONVERT(varchar, N.OpportunityID) + '##Oppertinute' AS [key], 
						'' AS CreateDate, 
						N.EntityID,
						E.Company, 
						ISNULL(oppc.ContactID, 0) AS EntitiyContactID, 
										   STUFF((
								SELECT DISTINCT ', ' + enc.FirstName + ' ' + enc.Surname
								FROM dbo.OpportunitiesContacts oc
								left join dbo.EntityContact enc on enc.EntityContactID = oc.ContactID
								WHERE oc.OpportunityID = N.OpportunityID 
								FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS EntityContactIDStr, 
								'Oppertinute' AS Expr1, 
								'' AS Lookup, 
								'' AS SubSubType,
								U_3_1.UserID, N.Notes, 
                                                   N.Product AS Expr2, N.CreatedDate as DateCreated, '' AS Expr4, 
												     '' AS Expr5, '' DivID, U_3_1.FirstName + ' ' + U_3_1.Surname AS [Created By], '' AS 'AssessmentID'
													 , '' AS Perc, N.OpportunityID AS ID, N.CreatedDate AS StartDate, N.CreatedDate AS EndDate
												   ,'' as LeadName, '' as DealName,
												   STUFF((
								SELECT DISTINCT ',' + COnvert(varchar,oppc.ContactID)
								FROM dbo.OpportunitiesContacts oppc
								WHERE oppc.OpportunityID = N.OpportunityID 
								FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') as ContIDStr,
								 null AS DateModified,null as MachineDetails
                        FROM dbo.Opportunities AS N 
						 LEFT OUTER JOIN Entity AS E ON N.EntityID = E.EntityID
						LEFT JOIN dbo.OpportunitiesContacts as oppc on oppc.OpportunityID = N.OpportunityID
						LEFT OUTER JOIN (SELECT UserID, FirstName, Surname FROM dbo.Users AS Users_4) AS U_3_1 ON U_3_1.UserID = N.CreatedBy
					) AS A_1 
					LEFT OUTER JOIN dbo.Lookup AS LD ON A_1.DivID = LD.LookupID 
					LEFT OUTER JOIN (SELECT        UserID,StaffID, ISNULL(FirstName, '') + ' ' + ISNULL(Surname, '') AS Assignee,Firstname, Surname
                               FROM            dbo.Users AS Users_1) AS U_1 ON A_1.AssignedTo = U_1.UserID
					LEFT OUTER JOIN (SELECT Firstname, Surname,StaffID, JobDepartment, StaffPicture FROM  dbo.Staff AS Users_1) AS S_1 ON S_1.StaffID = U_1.StaffID
GO