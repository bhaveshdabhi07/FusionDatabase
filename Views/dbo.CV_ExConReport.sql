SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE VIEW [dbo].[CV_ExConReport]
AS
SELECT        DM.DocID AS ClaimID, CONVERT(Varchar, DM.DocID) + '#' + DM.DocType AS DocTypeID, DM.DocType AS [Doc. Type], LEFT('00000000', 8 - LEN(DM.DocNo)) + CONVERT(varchar, DM.DocNo) AS [Doc. No.], 
                         LJD.Value AS Unit, S.StaffNum AS [Employee No.], S.Surname, S.Firstname AS [First Name], E.Company AS Client, P.ProjectNum AS [Project Code], DM.StockDescription AS Description, CONVERT(varchar, 
                         DM.DateCompleted, 111) AS [Doc. Date], CONVERT(VARCHAR, DM.ActualClaimDate, 111) AS [Actual Claim Date], DM.DocStatus AS Status, UA.[Authorised By], dbo.fnFormatNumber(ISNULL(DM.CostPriceEx, 0) 
                         * DM.Qty) AS [Total Excl. VAT], dbo.fnFormatNumber((ISNULL(DM.CostPriceEx, 0) * DM.Qty) * (ISNULL(DM.Tax, 0) / 100 + 1)) AS [Total Incl. VAT], DM.Memo AS [User Comments], 
                         DM.ApprComments AS [Approver Comments], DM.BillingStatus, UA.DefaultdivisionID AS DivID ,ROE,DM.Currency,
						 ISNULL(modul.ModuleName,'') as WorkcodeDetail,ISNULL(LEFT(cal.GeneralDescription,30),'') as Task,ISNULL(LEFT(callist.[Description],30),'') as SubTask
FROM            dbo.EXPENDITURE_MASTER AS DM LEFT OUTER JOIN
                             (SELECT        EntityID, accountnum, Company
                               FROM            dbo.Entity) AS E ON DM.ClientID = E.EntityID LEFT OUTER JOIN
                             (SELECT        ProjectID, ProjectName, ProjectNum
                               FROM            dbo.Projects) AS P ON DM.ProjectID = P.ProjectID LEFT OUTER JOIN
                             (SELECT        AssetID, SerialNo, StockID
                               FROM            dbo.AccASSET) AS A ON DM.AssetID = A.AssetID LEFT OUTER JOIN
                             (SELECT        UserID, StaffID, ISNULL(FirstName, '') + ' ' + ISNULL(Surname, '') AS [Created By]
                               FROM            dbo.Users) AS UC ON DM.ProcessedBy = UC.UserID LEFT OUTER JOIN
                             (SELECT        UserID, DefaultdivisionID, ISNULL(FirstName, '') + ' ' + ISNULL(Surname, '') AS [Authorised By]
                               FROM            dbo.Users AS Users_1) AS UA ON DM.CreatedBy = UA.UserID LEFT OUTER JOIN
                             (SELECT        StaffID, SupplierID, Departmentid, JobDepartment
                               FROM            dbo.Staff) AS SS ON SS.StaffID = UC.StaffID LEFT OUTER JOIN
                         dbo.Lookup AS LJD ON LJD.LookupID = SS.JobDepartment LEFT OUTER JOIN
                         dbo.Staff AS S ON S.StaffID = UC.StaffID LEFT OUTER JOIN
						 dbo.Modules AS modul ON DM.Workcode = modul.ModuleID LEFT OUTER JOIN
						 dbo.ClientActivityList AS cal ON DM.TaskID = cal.ClientActivityListID LEFT OUTER JOIN
						 dbo.ClientActivityListItem AS callist ON DM.SubTaskID = callist.ClientActivityListItemID
GO