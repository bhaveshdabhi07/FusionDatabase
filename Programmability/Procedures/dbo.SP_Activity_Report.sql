SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Activity_Report]
@UserID nvarchar(max) = null, 
@IsAdmin INT,
@DivID nvarchar(max) = null, 
@SearchType nVARCHAR(max) = null, 
@AddedByID nvarchar(max) = null, 
@AssignedToID nvarchar(max) = null, 
@Description VARCHAR(100) = null, 
@DateFrom DATETIME = null, 
@DateTo DATETIME = null, 
@DateType VARCHAR(100) = null, 
@LeadDealName VARCHAR(100) = null, 
@JobDepartmentID nvarchar(max) = null,
@StartDate datetime = null,
@EndDate datetime = null,
@Company nvarchar(max) = null,
@StatusList nvarchar(max) = null,
@KeyList nvarchar(max) = null,
@AreaCountry nvarchar(max) = null,
@ReportCategoryIDs nvarchar(max) = null,
@EntityID int = null,
@EntityContactID int = null,
@SubTypeList nvarchar(max) = null
AS
/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2018/11/21
Last modified by  :     Mubin Saiyed
Last modified     :     2021/03/02
Note			  :	    Added Addedby Pic for display
***************************************************************************/

--DECLARE @UserID nvarchar(max) = 23
--DECLARE @IsAdmin INT = 0
--DECLARE @DivID nvarchar(max) = null
--DECLARE @SearchType nVARCHAR(max) = null
--DECLARE @AddedByID nvarchar(max) = null
--DECLARE @AssignedToID nvarchar(max) = null
--DECLARE @Description VARCHAR(100) = null
--DECLARE @DateFrom DATETIME = null
--DECLARE @DateTo DATETIME = null
--DECLARE @DateType VARCHAR(100) = null
--DECLARE @LeadDealName VARCHAR(100) = null
--DECLARE @JobDepartmentID nvarchar(max) = null
--DECLARE @StartDate datetime = '2020-09-01 00:00:00'
--DECLARE @EndDate datetime = '2020-10-31 23:59:59'
--DECLARE @Company nvarchar(max) = null
--DECLARE @StatusList nvarchar(max) = null
--DECLARE @KeyList nvarchar(max) = null
--DECLARE @AreaCountry nvarchar(max) = null
--DECLARE @ReportCategoryIDs nvarchar(max) = null

IF (Select IsSalesManager From Staff S Left Join USers U ON S.StaffID = U.StaffID Where UserID = @UserID) = 1
BEGIN
SET @IsAdmin = 1
END

IF @IsAdmin = 1 AND @AssignedToID IS NULL
BEGIN
SET @AssignedToID = STUFF((SELECT ','+ CAST(t.UserID as varchar) FROM Users t FOR XML PATH('')), 1, 1, '')
END

IF @IsAdmin = 0 AND @AssignedToID IS NULL
BEGIN
SET @AssignedToID = CAST(@UserID as varchar)
END
--SET ARITHABORT ON

DECLARE @UDTAble UDTActivityReport;

 
--IF @SearchType = 'Summary' OR @SearchType = 'Oppertinute'
IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR(CharIndex(',' + convert(varchar,'Oppertinute' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN 
insert into @UDTAble 

SELECT * from [dbo].FnActivityReportOppertinute(@UserID, @IsAdmin, @DivID, @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList);
END


--IF @SearchType = 'Summary' OR @SearchType = 'Action'
IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR(CharIndex(',' + convert(varchar,'Action' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN 
insert into @UDTAble 
select * from [dbo].FnActivityReportAction(@UserID, @IsAdmin, @DivID, @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList);
END


--IF @SearchType = 'Summary' OR @SearchType = 'Call'
IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR (CharIndex(',' + convert(varchar,'Call' ) +',' ,  ',' + @SearchType + ',') > 0)  OR (CharIndex(',' + convert(varchar,'Advanced Call' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN
insert into @UDTAble 


select * from [dbo].FnActivityReportCallLog(@UserID, @IsAdmin, @DivID, @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList);
END

--IF @SearchType = 'Summary' OR @SearchType = 'Appointment'
IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR(CharIndex(',' + convert(varchar,'Appointment' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN
insert into @UDTAble 
select * from [dbo].FnActivityReportAppointment(@UserID, @IsAdmin, @DivID,  @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList);
END


--IF @SearchType = 'Summary' OR @SearchType = 'Job'
IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR(CharIndex(',' + convert(varchar,'Job' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN
insert into @UDTAble 
select * from [dbo].FnActivityReportJob(@UserID, @IsAdmin, @DivID, @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList);
END

--IF @SearchType = 'Summary' OR @SearchType = 'Note'
IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR(CharIndex(',' + convert(varchar,'Note' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN
insert into @UDTAble 
select * from [dbo].FnActivityReportNote(@UserID, @IsAdmin, @DivID, @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList);
END

--IF @SearchType = 'Summary' OR @SearchType = 'Ticket'
IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR(CharIndex(',' + convert(varchar,'Ticket' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN
insert into @UDTAble 
select * from [dbo].FnActivityReportTicket(@UserID, @IsAdmin, @DivID, @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList);
END

--IF @SearchType = 'Summary' OR @SearchType = 'Task'
IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR(CharIndex(',' + convert(varchar,'Task' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN
insert into @UDTAble 
select * from [dbo].FnActivityReportTask(@UserID, @IsAdmin, @DivID, @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList);
END

IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR(CharIndex(',' + convert(varchar,'Email' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN
insert into @UDTAble 
select * from [dbo].FnActivityReportEmailSMS(@UserID, @IsAdmin, @DivID, @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList,'Email');
END

IF ((@SearchType IS NULL Or CharIndex(',' + convert(varchar,'Summary' ) +',' ,  ',' + @SearchType + ',') > 0)  OR(CharIndex(',' + convert(varchar,'SMS' ) +',' ,  ',' + @SearchType + ',') > 0))
BEGIN
insert into @UDTAble 
select * from [dbo].FnActivityReportEmailSMS(@UserID, @IsAdmin, @DivID, @AddedByID, @AssignedToID, @Description, @DateFrom, @DateTo, @DateType, @LeadDealName, @JobDepartmentID,@StartDate,@EndDate,@KeyList,'SMS');
END

IF (@IsAdmin = 1)
BEGIN
SELECT 
   A.[key],
   A.DivID, 
   LD.Value AS Division, 
   A.DateCreated as DateCreated , 
   A.Type, 
   A.SubType, 
   A.Description,
   A.Subject, 
   CASE WHEN A.AssignedTo < 0 THEN CONVERT(varchar, abs(A.AssignedTo))+ ' Assignees' ELSE U_1.Assignee END AS Assignee, 
   CASE WHEN A.[Next Date] IS NULL THEN '' ELSE CAST(A.[Next Date] as DateTime) END AS [Next_Date], 
   A.Status, 
   A.StatusColor,
   ISNULL(A.[Created By],'') as [Created_By], 
   A.EntityID, 
   A.EntityContactID, 
   CONVERT(varchar,A.EntityContactIDStr) AS EntityContactIDStr, 
   A.Perc, 
   A.ID, 
   A.StartDate,
   A.EndDate, 
   A.AssignedTo, 
   A.LeadName, 
   A.DealName, 
   A.CreatedBy, 
   S_1.JobDepartment,
S_1.Firstname,
S_1.Surname,
S_1.StaffPicture,
S_2.StaffPicture AddedByPic,
iif(A.EntityID is not null,e.Company,(isnull(S_3.Firstname,'')+' '+isnull(S_3.Surname,''))) Company,
A.IsCompleted,
RC.Value as ReportCategory,
A.Location,
A.EntityContactIDs,
e.accountnum AccountNumber,
[ContCellNo] = JSON_VALUE(
						REPLACE(
							(Select _ = ISNULL(ec.Cell,'') From EntityContact ec Where (CharIndex(',' + convert(varchar,ec.EntityContactID) +',' ,  ',' + A.EntityContactIDs + ',') > 0) FOR JSON PATH)
							,'"},{"_":"',', '),'$[0]._'),
[ContTelNo] = JSON_VALUE(
						REPLACE(
							(Select _ = ISNULL(ecc.Phone1,'') From EntityContact ecc Where (CharIndex(',' + convert(varchar,ecc.EntityContactID) +',' ,  ',' + A.EntityContactIDs + ',') > 0) FOR JSON PATH)
							,'"},{"_":"',', '),'$[0]._'),
ett.Value as EntityType,
ISNULL(aa.Actions,'') as VisitReport
FROM  @UDTAble AS A
LEFT JOIN Lookup AS LD 
      ON A.DivID = LD.LookupID
LEFT JOIN (SELECT UserID, ISNULL(FirstName, '') + ' ' + ISNULL(Surname, '') AS Assignee FROM Users AS Users_1) AS U_1 
      ON A.AssignedTo = U_1.UserID
LEFT JOIN (SELECT ss.Firstname, ss.Surname, ss.StaffPicture, ss.StaffID, ss.JobDepartment,u.UserID FROM Staff ss join Users u on ss.StaffID = u.StaffID) AS S_1 
      ON S_1.UserID = A.AssignedTo
LEFT JOIN (SELECT ss.Firstname, ss.Surname, ss.StaffPicture, ss.StaffID, ss.JobDepartment,u.UserID FROM Staff ss join Users u on ss.StaffID = u.StaffID) AS S_2 
      ON S_2.UserID = A.CreatedBy
LEFT JOIN Entity e on A.EntityID = e.EntityID
LEFT JOIN LeadDetails ldd on A.LeadID = ldd.LeadID
LEFT JOIN Lookup AS ett 
      ON ldd.EntityTypeID = ett.LookupID
LEFT JOIN Lookup AS RC 
      ON e.ReportCategoryID = RC.LookupID
LEFT JOIN Appointment AS aa 
      ON A.Type = 'Appointment' AND A.ID = aa.AppointmentID
LEFT JOIN Staff S_3 on A.StaffID = S_3.StaffID
WHERE (@Company IS NULL OR (e.Company LIKE '%'+@Company+'%' or (isnull(S_3.Firstname,'')+' '+isnull(S_3.Surname,'')) LIKE '%'+@Company+'%')) 
AND (@EntityID IS NULL OR A.EntityID = @EntityID)
AND (@EntityContactID IS NULL OR CharIndex(',' + convert(varchar,@EntityContactID) +',' ,  ',' + A.EntityContactIDs + ',') > 0)
AND (@AreaCountry IS NULL OR A.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))
AND (@StatusList IS NULL OR CharIndex(',' + convert(varchar,A.Status ) +',' ,  ',' + @StatusList + ',') > 0)
AND (@SubTypeList IS NULL OR CharIndex(',' + convert(varchar,A.SubTypeID ) +',' ,  ',' + @SubTypeList + ',') > 0)
AND (@ReportCategoryIDs IS NULL OR CharIndex(',' + convert(varchar,e.ReportCategoryID) +',' ,  ',' + @ReportCategoryIDs + ',') > 0)
Order By A.[Next Date] desc
END

IF (@IsAdmin = 0)
BEGIN
SELECT 
   A.[key],
   A.DivID, 
   LD.Value AS Division, 
   A.DateCreated as DateCreated , 
   A.Type, 
   A.SubType, 
   A.Description,
   A.Subject, 
   CASE WHEN A.AssignedTo < 0 THEN CONVERT(varchar, abs(A.AssignedTo))+ ' Assignees' ELSE U_1.Assignee END AS Assignee, 
   CASE WHEN A.[Next Date] IS NULL THEN '' ELSE CAST(A.[Next Date] as DateTime) END AS [Next_Date], 
   A.Status, 
   A.StatusColor,
   A.[Created By], 
   A.EntityID, 
   A.EntityContactID, 
   CONVERT(varchar, A.EntityContactIDStr) AS EntityContactIDStr, 
   A.Perc, 
   A.ID, 
   A.StartDate,
   A.EndDate, 
   A.AssignedTo, 
   A.LeadName, 
   A.DealName, 
   A.CreatedBy, 
   S_1.JobDepartment,
S_1.Firstname,
S_1.Surname,
S_1.StaffPicture,
S_2.StaffPicture AddedByPic,
iif(A.EntityID is not null,e.Company,(isnull(S_3.Firstname,'')+' '+isnull(S_3.Surname,''))) Company,
A.IsCompleted,
RC.Value as ReportCategory,
A.Location,
A.EntityContactIDs,
e.accountnum AccountNumber,
[ContCellNo] = JSON_VALUE(
						REPLACE(
							(Select _ = ISNULL(ec.Cell,'') From EntityContact ec Where (CharIndex(',' + convert(varchar,ec.EntityContactID) +',' ,  ',' + A.EntityContactIDs + ',') > 0) FOR JSON PATH)
							,'"},{"_":"',', '),'$[0]._'),
[ContTelNo] = JSON_VALUE(
						REPLACE(
							(Select _ = ISNULL(ecc.Phone1,'') From EntityContact ecc Where (CharIndex(',' + convert(varchar,ecc.EntityContactID) +',' ,  ',' + A.EntityContactIDs + ',') > 0) FOR JSON PATH)
							,'"},{"_":"',', '),'$[0]._'),
ett.Value as EntityType,
ISNULL(aa.Actions,'') as VisitReport
FROM  @UDTAble AS A
LEFT JOIN Lookup AS LD 
      ON A.DivID = LD.LookupID
LEFT JOIN (SELECT UserID, ISNULL(FirstName, '') + ' ' + ISNULL(Surname, '') AS Assignee FROM      Users AS Users_1) AS U_1 
      ON A.AssignedTo = U_1.UserID
LEFT JOIN (SELECT ss.Firstname, ss.Surname, ss.StaffPicture, ss.StaffID, ss.JobDepartment,u.UserID FROM Staff ss join Users u on ss.StaffID = u.StaffID) AS S_1 
      ON S_1.UserID = A.AssignedTo
LEFT JOIN (SELECT ss.Firstname, ss.Surname, ss.StaffPicture, ss.StaffID, ss.JobDepartment,u.UserID FROM Staff ss join Users u on ss.StaffID = u.StaffID) AS S_2 
      ON S_2.UserID = A.CreatedBy
LEFT JOIN Entity e on A.EntityID = e.EntityID
LEFT JOIN LeadDetails ldd on A.LeadID = ldd.LeadID
LEFT JOIN Lookup AS ett 
      ON ldd.EntityTypeID = ett.LookupID
LEFT JOIN Lookup AS RC 
      ON e.ReportCategoryID = RC.LookupID
LEFT JOIN Appointment AS aa 
      ON A.Type = 'Appointment' AND A.ID = aa.AppointmentID
LEFT JOIN Staff S_3 on A.StaffID = S_3.StaffID
WHERE (@Company IS NULL OR (e.Company LIKE '%'+@Company+'%' or (isnull(S_3.Firstname,'')+' '+isnull(S_3.Surname,'')) LIKE '%'+@Company+'%'))
AND (@EntityID IS NULL OR A.EntityID = @EntityID)
AND (@EntityContactID IS NULL OR CharIndex(',' + convert(varchar,@EntityContactID) +',' ,  ',' + A.EntityContactIDs + ',') > 0)
AND (@AreaCountry IS NULL OR A.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))
AND (@StatusList IS NULL OR CharIndex(',' + convert(varchar,A.Status ) +',' ,  ',' + @StatusList + ',') > 0)
AND (@SubTypeList IS NULL OR CharIndex(',' + convert(varchar,A.SubTypeID ) +',' ,  ',' + @SubTypeList + ',') > 0)
AND (@ReportCategoryIDs IS NULL OR CharIndex(',' + convert(varchar,e.ReportCategoryID) +',' ,  ',' + @ReportCategoryIDs + ',') > 0)
AND (A.AssignedTo = @UserID OR S_1.UserID = @USerID)
Order By A.[Next Date] DESC
END
GO