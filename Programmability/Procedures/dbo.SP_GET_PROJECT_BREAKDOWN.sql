SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GET_PROJECT_BREAKDOWN]
(
@FirstDate as DATETIME,
@LastDate as DATETIME,
@ProjectID as INT,
@EntityID as INT,
@StaffIDs as NVARCHAR(max)
)
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2020-10-16
Last modified by  :     
Last modified     :     
Comments          :  
***************************************************************************/
AS

--------------------------- PROJECT BREAKDOWN REPORT --------------------------------------------------

SELECT
  ISNULL(P.ProjectNum,'') + ' - ' + ISNULL(P.ProjectName,'') AS ProjectName,
  ISNULL(dbo.GetProjectManagers(P.ProjectID),'') AS ProjectManager,
  ss.Firstname,
  ss.Surname,
  l.Value as BusinessUnit,
  Convert(money,ISNULL((SELECT SUM(A.HoursDone) FROM (SELECT DISTINCT
    ISNULL(SUM(ISNULL(HoursDone,0)),0) AS [HoursDone]
  FROM Timesheet
  LEFT JOIN DevAppointment ON DevAppointment.DevApptID = Timesheet.DevApptID
  LEFT JOIN Modules ON Modules.ModuleID = Timesheet.ModuleID
  WHERE Timesheet.ProjectID = P.ProjectID
  AND DevAppointment.ForUserId = uu.UserID
  AND CAST(Timesheet.TimesheetDate as DATE) >= CAST(@FirstDate as DATE) AND CAST(Timesheet.TimesheetDate as DATE) <= CAST(@LastDate as DATE)
  AND DevAppointment.DevApptStatus = (SELECT TOP 1 LookupID FROM Lookup WHERE Class LIKE 'DevApptStatus' AND Value LIKE 'Authorised')) A),0)) AS HoursDone,

    Convert(money,ISNULL((SELECT SUM(A.PerDiemCountry) FROM ((SELECT
    SUM(ISNULL(EM.Qty, 0) * (ISNULL(EM.CostPriceEx,0) + (ISNULL(EM.CostPriceEx, 0) * (EM.Tax / 100)))) AS [PerDiemCountry]
  FROM EXPENDITURE_MASTER EM
  LEFT JOIN AccStock AccS
    ON AccS.StockID = EM.StockID
  LEFT JOIN Lookup L
    ON L.LookupID = AccS.StockType
  LEFT JOIN LinkLookup LL
	ON LL.LinkLookupID = AccS.SubTypeID
	LEFT JOIN Users u
	ON EM.CreatedBy = u.UserID
  WHERE L.Value LIKE 'Claims'
  AND LL.Value NOT LIKE 'Additional Costs'
  AND LL.Value NOT LIKE 'Rates'
  AND EM.ProjectID = P.ProjectID
  AND EM.DocStatus LIKE 'Approved'
  AND u.StaffID = ss.StaffID
  AND CAST(EM.ActualClaimDate as DATE) >= CAST(@FirstDate as DATE) AND CAST(EM.ActualClaimDate as DATE) <= CAST(@LastDate as DATE))) A),0)) AS TotalPerDiemCountry,

  Convert(money,ISNULL((SELECT SUM(A.TravelPerDiem) FROM ((SELECT
    SUM(ISNULL(EM.Qty, 0) * (ISNULL(EM.CostPriceEx,0) + (ISNULL(EM.CostPriceEx, 0) * (EM.Tax / 100)))) AS [TravelPerDiem]
  FROM EXPENDITURE_MASTER EM
  LEFT JOIN AccStock AccS
    ON AccS.StockID = EM.StockID
	LEFT JOIN Users u
	ON EM.CreatedBy = u.UserID
  WHERE AccS.StockDescription LIKE '%Travel Per Diem Rates%'
  AND EM.ProjectID = P.ProjectID
  AND EM.DocStatus LIKE 'Approved'
  AND u.StaffID = ss.StaffID
  AND CAST(EM.ActualClaimDate as DATE) >= CAST(@FirstDate as DATE) AND CAST(EM.ActualClaimDate as DATE) <= CAST(@LastDate as DATE))) A),0)) AS TotalTravelPerDiem,

  Convert(money,ISNULL((SELECT SUM(A.AdditionalCosts) FROM ((SELECT
    SUM(ISNULL(EM.Qty, 0) * (ISNULL(EM.CostPriceEx,0) + (ISNULL(EM.CostPriceEx, 0) * (EM.Tax / 100)))) AS [AdditionalCosts]
  FROM EXPENDITURE_MASTER EM
  LEFT JOIN AccStock AccS
    ON AccS.StockID = EM.StockID
  LEFT JOIN Lookup L
    ON L.LookupID = AccS.StockType
  LEFT JOIN LinkLookup LL
	ON LL.LinkLookupID = AccS.SubTypeID
	LEFT JOIN Users u
	ON EM.CreatedBy = u.UserID
  WHERE L.Value LIKE 'Claims'
  AND LL.Value LIKE '%Additional Costs%'
  AND EM.ProjectID = P.ProjectID
  AND EM.DocStatus LIKE 'Approved'
  AND u.StaffID = ss.StaffID
  AND CAST(EM.ActualClaimDate as DATE) >= CAST(@FirstDate as DATE) AND CAST(EM.ActualClaimDate as DATE) <= CAST(@LastDate as DATE))) A),0)) AS TotalCost

FROM Projects P
LEFT JOIN Staff ss on 1 = 1
LEFT JOIN Users uu on ss.StaffID = uu.StaffID
LEFT JOIN Lookup l on ss.JobDepartment = l.LookupID
WHERE P.ProjectName IS NOT NULL AND
(@ProjectID IS NULL OR P.ProjectID = @ProjectID)
AND (@EntityID IS NULL OR P.EntityID = @EntityID)
AND (@StaffIDs IS NULL OR CharIndex(',' + convert(varchar,ss.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0)



---------- DETAILED PROJECT REPORT PER PERSON -----------------------------------------------------

--Create Temp Table
DECLARE @Temp TABLE
(
[Company] varchar(1000),
[ProjectNo] varchar(50),
[Project] varchar(500),
[Module] varchar(500),
[StaffID] int,
[Staff] varchar(200),
[Date] datetime,
[Hours] decimal(18,2),
[Comments] varchar(4000)
)

--Populate Temp Table
INSERT INTO @Temp
SELECT 
isnull(E.Company,''),
isnull(P.ProjectNum,convert(varchar,P.ProjectID)),
isnull(P.ProjectName,''),
isnull(M.ModuleName,''),
S.StaffID,
S.Staff,
DA.[Date],
ISNULL(DateDiff(n, DA.[Date], DA.EndDate) /60.00,0) as Hours,
CASE WHEN LEN(DA.Notes) > 1 THEN LEFT(DA.Notes, 4000) ELSE LEFT(ISNULL(M.ModuleName,''), 4000) END
FROM
	(	
		--Timesheets not yet authorised
		SELECT ForUserID, ProjectID, ModuleID,DevApptStatus,[Date],EndDate,EntityID,Notes,[Subject],DA.GeneralDescription, null as [OverrideRate], isnull(T.NeedInvoice,0) as [BillingStatusID], 1 as [LineStatusID]
		FROM DevAppointment DA
		LEFT JOIN (SELECT TimesheetID, DevApptID, NeedInvoice FROM Timesheet) T
			ON DA.DevApptID = T.DevApptID
		WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)
		
		UNION ALL
		--Timesheets already authorised
		SELECT UserID, ProjectID, ModuleID, null as [DevapptStatus], Timesheetdate, dateadd(n,TotalHours * 60.00 ,Timesheetdate),EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0),isnull(LineStatusID,1)
		FROM TimesheetBilling
	) DA
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON DA.ForUserID = U.UserID
LEFT JOIN (SELECT StaffID, isnull(firstname,'') + ' ' + isnull(surname,'') as [Staff], StaffNum, JobDepartment, IsPermanent FROM Staff) S
	ON U.StaffID = S.StaffID
LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, EntityID,DivID, projectTypeID, JobDepartmentID FROM Projects) P
	ON DA.ProjectID = P.ProjectID
LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID,[Status] FROM Modules) M
	ON DA.ModuleID = M.ModuleID
LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) E
	ON DA.EntityID = E.EntityID
WHERE CAST(DA.Date as date) >= CAST(@FirstDate as date) AND  Cast(DA.Date as date) <= Cast(@LastDate as date)
AND (@StaffIDs IS NULL OR CharIndex(',' + convert(varchar,U.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0)
AND (@ProjectID IS NULL OR DA.ProjectID = @ProjectID)
AND (@EntityID IS NULL OR P.EntityID = @EntityID)

select * from @Temp


---------------------- CLAIMS REPORT -----------------------------------------------------------------


SELECT 
  E.Company as [ClientName],
  P.ProjectNum as [ProjectCode],
  P.ProjectName  as [Project],
  DM.Memo AS [StaffComments],
  DM.StockCode as [StockCode],
  DM.StockDescription as [Description],
  DM.Qty,
  DM.DateCreated,
  DM.DateCompleted,
  DM.ActualClaimDate,
  UC.[CreatedBy],
  isnull(CostPriceEx,0) * qty as [TotalEstCost],
  isnull(CostPriceEx,0) * Qty  as [TotalExVAT],
  isnull(CostPriceEx,0) * Qty * (isnull(Tax,0) /100 + 1) - (isnull(CostPriceEx,0) * Qty )  as [TotalVAT],
  isnull(CostPriceEx,0) * Qty * (isnull(Tax,0) /100 + 1)  as [TotalInclVAT]
FROM EXPENDITURE_MASTER DM
LEFT JOIN (SELECT EntityID, AccountNum, Company FROM Entity) E
	ON DM.ClientID = E.EntityID
LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum  FROM Projects) P
	ON DM.ProjectID = P.ProjectID
LEFT JOIN (SELECT StockID, StockDescription FROM AccStock) AStk
	ON DM.StockID = AStk.StockID
LEFT JOIN (SELECT userID, StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'''') as [CreatedBy] FROM Users) UC
	ON DM.CreatedBy = UC.UserID
LEFT JOIN (SELECT StaffID, SupplierID, DepartmentID, JobDepartment FROM Staff) SS
  ON SS.StaffID = UC.StaffID
where P.ProjectID IS NOT NULL
AND CAST(DM.ActualClaimDate as date) >= CAST(@FirstDate as date) AND  Cast(DM.ActualClaimDate as date) <= Cast(@LastDate as date)
AND (@StaffIDs IS NULL OR CharIndex(',' + convert(varchar,SS.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0)
AND (@ProjectID IS NULL OR DM.ProjectID = @ProjectID)
AND (@EntityID IS NULL OR DM.ClientID = @EntityID)
ORDER BY DocID Desc
GO