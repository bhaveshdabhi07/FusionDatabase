SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_MANAGE_BOOKING_LIST](    
 @Start AS INT,    
 @Length AS INT,    
 @SortBy as int ,    
 @SortOrder as Nvarchar(max),    
 @UserID as int,    
 @RoleID as int,    
 @Company as Nvarchar(max) = null,    
 @ContactDetails as Nvarchar(max) = null,    
 @Status as Nvarchar(max) = null,    
 @Assignee as Nvarchar(max) = null,    
 @FromDate as datetime = null,    
 @ToDate as datetime = null,    
 @StaffCalendarIDs as Nvarchar(max) = null,    
 @ShiftTypeIDs as Nvarchar(max) = null,    
 @JobRoleIDs as Nvarchar(max) = null,    
 @JobName as Nvarchar(max) = null,    
 @Types as Nvarchar(max) = null,    
 @CreatedBy nvarchar(max) = null,    
 @CreatedByStartDate datetime = null,    
 @CreatedByEndDate datetime = null,    
 @StaffName as Nvarchar(max) = null,    
 @CellNo as Nvarchar(max) = null,    
 @IDNumber as Nvarchar(max) = null,    
 @StaffCode as Nvarchar(max) = null,
 @DivisionIDs as Nvarchar(max) = null,
 @Wildcard as Nvarchar(max) = null,
 @EntityID AS INT=null
 )    
 AS    
 BEGIN    
--Created by : Bhavesh Dabhi    
--Created date : 2023/09/20    
--Modified by :  Hashir
--Last modified : 2025/01/06
--Comments    :  Add Created Date Column
    
if @Length = -1 Set @Length = 2147483647      
    
DECLARE @BookedStatusID varchar(10) = (select SettingValue from SystemSetting where SettingName = 'BOOKED_CALENDAR_STATUS')    
    
  IF OBJECT_ID(N'tempdb..#StaffCalIDs', 'U') IS NOT NULL BEGIN DROP TABLE #StaffCalIDs END    
 CREATE TABLE #StaffCalIDs    
 (    
  ID int Identity(1,1),    
  StaffCalendarID int    
 )    
    
 IF (@Assignee IS NOT NULL OR @Wildcard IS NOT NULL)    
 Begin    
  insert into #StaffCalIDs(StaffCalendarID)    
  select StaffCalendarID from StaffCalendarAssignee sca 
  join Users u on sca.StaffID = u.UserID
  where (@Assignee IS NULL OR CharIndex(',' + convert(varchar,sca.StaffID) +',' ,  ',' + @Assignee + ',') > 0)
  AND (@Wildcard IS NULL OR (u.FirstName + ' ' + u.Surname) LIKE '%'+@Wildcard+'%')
 End   
 
  IF (@JobRoleIDs IS NOT NULL OR @Wildcard IS NOT NULL)    
 Begin    
  insert into #StaffCalIDs(StaffCalendarID)    
  select StaffCalendarID from StaffBookingJobRole scj 
  join Lookup l on scj.JobRoleID = l.LookupID
  where (@JobRoleIDs IS NULL OR CharIndex(',' + convert(varchar,scj.JobRoleID) +',' ,  ',' + @JobRoleIDs + ',') > 0)
  AND (@Wildcard IS NULL OR l.Value LIKE '%'+@Wildcard+'%')
 End   
    
 IF(@ShiftTypeIDs IS NOT NULL OR @Wildcard IS NOT NULL)    
 BEGIN    
  Insert into #StaffCalIDs(StaffCalendarID)    
  select StaffCalendarID from StaffBookingDate sbd left join Lookup l on sbd.ShiftTypeID = l.LookupID
  where (@ShiftTypeIDs IS NULL OR CharIndex(',' + convert(nvarchar(max),ShiftTypeID) +',' ,  ',' + @ShiftTypeIDs + ',') > 0)
  AND (@Wildcard IS NULL OR l.Value LIKE '%'+@Wildcard+'%')
 END    
    
 IF (@StaffName IS NOT NULL OR @CellNo IS NOT NULL OR @IDNumber IS NOT NULL OR @StaffCode IS NOT NULL OR @Wildcard IS NOT NULL)    
 Begin    
  insert into #StaffCalIDs(StaffCalendarID)    
  select StaffCalendarID from StaffBookingDate sbd 
  join Staff s on sbd.StaffID = s.StaffID   
  left join Lookup l on sbd.StatusID = l.LookupID
  left join Lookup st on sbd.ShiftTypeID = st.LookupID
  where (@StaffName IS NULL OR s.Firstname LIKE '%'+@StaffName+'%' OR s.Surname LIKE '%'+@StaffName+'%')    
  AND (@CellNo IS NULL OR s.Cell LIKE '%'+@CellNo+'%' OR s.BusCell LIKE '%'+@CellNo+'%')    
  AND (@IDNumber IS NULL OR s.IDNum LIKE '%'+@IDNumber+'%')    
  AND (@StaffCode IS NULL OR s.StaffNum LIKE '%'+@StaffCode+'%')  
  AND (@Wildcard IS NULL OR s.Firstname LIKE '%'+@Wildcard+'%' OR s.Surname LIKE '%'+@Wildcard+'%'
  OR s.Cell LIKE '%'+@Wildcard+'%' OR s.BusCell LIKE '%'+@Wildcard+'%'
   OR s.IDNum LIKE '%'+@Wildcard+'%'
    OR s.StaffNum LIKE '%'+@Wildcard+'%'
	OR sbd.Notes LIKE '%'+@Wildcard+'%'
	OR sbd.TimesheetPONumber LIKE '%'+@Wildcard+'%'
	OR sbd.Reference LIKE '%'+@Wildcard+'%'
	OR l.Value LIKE '%'+@Wildcard+'%'
	OR st.Value LIKE '%'+@Wildcard+'%')  
 End    

 select lk.LookupID JobRoleID into #DivisionRoleIDs from Lookup  lk
 join LookupDivision ld on lk.LookupID=ld.LookupID
  where Class='StaffJobRoles' and isnull(@DivisionIDs,'')!='' and CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionIDs + ',') > 0  
  
-- NEW: Create base bookings table to store IDs without status filter
IF OBJECT_ID(N'tempdb..#BaseBookings', 'U') IS NOT NULL BEGIN DROP TABLE #BaseBookings END
CREATE TABLE #BaseBookings (StaffCalendarID INT PRIMARY KEY)

-- Populate base bookings with all non-status filters
INSERT INTO #BaseBookings (StaffCalendarID)
SELECT DISTINCT sc.StaffCalendarID
FROM StaffCalendar sc    
LEFT JOIN Entity e ON sc.EntityID = e.EntityID    
LEFT JOIN EntityContact ec ON sc.EntityContactID = ec.EntityContactID    
LEFT JOIN EntityContact dc ON sc.DepartmentContactID = dc.EntityContactID    
LEFT JOIN Projects p ON sc.JobID = p.ProjectID    
WHERE (@Company IS NULL OR ISNULL(e.Company,'') LIKE '%' + @Company + '%')    
AND (@ContactDetails IS NULL OR ISNULL(ec.FirstName + ' ' + ec.Surname,'') LIKE '%' + @ContactDetails + '%')    
AND (@Assignee IS NULL OR sc.StaffCalendarID IN (SELECT StaffCalendarID FROM #StaffCalIDs))    
AND (@ShiftTypeIDs IS NULL OR sc.StaffCalendarID IN (SELECT StaffCalendarID FROM #StaffCalIDs))    
AND (@FromDate IS NULL OR CAST(sc.StartDate AS DATE) >= CAST(@FromDate AS DATE))    
AND (@ToDate IS NULL OR CAST(sc.EndDate AS DATE) <= CAST(@ToDate AS DATE))    
AND (@CreatedByStartDate IS NULL OR CAST(sc.DateCreated AS DATE) >= CAST(@CreatedByStartDate AS DATE))    
AND (@CreatedByEndDate IS NULL OR CAST(sc.DateCreated AS DATE) <= CAST(@CreatedByEndDate AS DATE))    
AND (@StaffCalendarIDs IS NULL OR CHARINDEX(',' + CONVERT(VARCHAR, sc.StaffCalendarID) + ',', ',' + @StaffCalendarIDs + ',') > 0)    
AND (@JobRoleIDs IS NULL OR CHARINDEX(',' + CONVERT(VARCHAR, sc.JobRoleID) + ',', ',' + @JobRoleIDs + ',') > 0)    
AND (@Types IS NULL OR CHARINDEX(',' + CONVERT(VARCHAR, sc.StaffCalendarTypeID) + ',', ',' + @Types + ',') > 0)    
AND (@CreatedBy IS NULL OR CHARINDEX(',' + CONVERT(VARCHAR, sc.CreatedBy) + ',', ',' + @CreatedBy + ',') > 0)    
AND (@JobName IS NULL OR ISNULL(p.JobCode,'') LIKE '%' + @JobName + '%' OR ISNULL(p.ProjectNum,'') LIKE '%' + @JobName + '%' OR ISNULL(p.ProjectName,'') LIKE '%' + @JobName + '%')    
AND (@StaffName IS NULL OR sc.StaffCalendarID IN (SELECT StaffCalendarID FROM #StaffCalIDs))    
AND (@CellNo IS NULL OR sc.StaffCalendarID IN (SELECT StaffCalendarID FROM #StaffCalIDs))    
AND (@IDNumber IS NULL OR sc.StaffCalendarID IN (SELECT StaffCalendarID FROM #StaffCalIDs))    
AND (@StaffCode IS NULL OR sc.StaffCalendarID IN (SELECT StaffCalendarID FROM #StaffCalIDs)) 
AND (@DivisionIDs IS NULL OR sc.JobRoleID IN (SELECT JobRoleID FROM #DivisionRoleIDs)) 
AND (@Wildcard IS NULL 
    OR ISNULL(e.Company,'') LIKE '%' + @Wildcard + '%' 
    OR ISNULL(ec.FirstName + ' ' + ec.Surname,'') LIKE '%' + @Wildcard + '%' 
    OR ISNULL(sc.Description,'') LIKE '%' + @Wildcard + '%' 
    OR ISNULL(sc.PONumber,'') LIKE '%' + @Wildcard + '%' 
    OR CAST(sc.StaffCalendarID AS VARCHAR(10)) LIKE '%' + @Wildcard + '%'
    OR sc.StaffCalendarID IN (SELECT StaffCalendarID FROM #StaffCalIDs))
AND (@EntityID IS NULL OR sc.EntityID = @EntityID)

 Declare @Count int    
  IF OBJECT_ID(N'tempdb..#BookingList', 'U') IS NOT NULL BEGIN DROP TABLE #BookingList END    
 CREATE TABLE #BookingList    
 (    
  ID int Identity(1,1),    
  StaffCalendarID int,
  EntityID int,
  Company nvarchar(max),    
  EntityContactID int,
  ContactName nvarchar(max),    
  AssigneeWithImage nvarchar(max),    
  StaffCalendarStatusID int,    
  StatusName nvarchar(max),    
  StatusColor nvarchar(max),    
  StaffCalendarType nvarchar(max),    
  StaffCalendarTypeColor nvarchar(max),    
  FromDate datetime,    
  ToDate datetime,    
  JobRole varchar(200),    
  DepartmentContact varchar(200),    
  JobName varchar(200),    
  Departments varchar(2000),    
  CompanyAddress varchar(1000),    
  Description varchar(1000),    
  TotalStaff int,    
  IsBooked bit,
  CreatedDate datetime
 )    
    
 Insert into #BookingList(StaffCalendarID,EntityID,Company,EntityContactID,ContactName,AssigneeWithImage,StaffCalendarStatusID,StatusName,StatusColor,StaffCalendarType,StaffCalendarTypeColor,    
 FromDate,ToDate,JobRole,DepartmentContact,JobName,Departments,CompanyAddress,Description,TotalStaff,IsBooked,CreatedDate)    
 select     
 sc.StaffCalendarID, 
 e.EntityID,
 e.Company,    
 ec.EntityContactID,
 ec.FirstName + ' ' + ec.Surname as ContactName,    
 AssigneeWithImage = JSON_VALUE(      
        REPLACE(      
         (Select _ = CAST(U.FirstName +' '+ U.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) From StaffCalendarAssignee SCA Left Join Users U ON SCA.StaffID = U.UserID Left Join Staff S ON U.StaffID = S.StaffID Where SCA.StaffCalendarID = sc.StaffCalendarID FOR JSON PATH)      
         ,'"},{"_":"',', '),'$[0]._'),      
 sc.StaffCalendarStatusID,    
 l.Value as StatusName,    
 ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = sc.StaffCalendarStatusID AND isListStatus = 1 and ClassType = 'BookingStatus'),    
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = sc.StaffCalendarStatusID AND isListStatus = 1and ClassType = 'BookingStatus'),'#000000')) as StatusColor,    
 t.Value as StaffCalendarType,    
 t.Colour as StaffCalendarTypeColor,    
 CONVERT(DATETIME, CONVERT(CHAR(8), sc.StartDate, 112) + ' ' + CONVERT(CHAR(8), sc.StartTime, 108)) as StartDate,    
 CONVERT(DATETIME, CONVERT(CHAR(8), sc.EndDate, 112) + ' ' + CONVERT(CHAR(8), sc.EndTime, 108)) as EndDate,    
 JobRole = JSON_VALUE(      
        REPLACE(      
         (Select _ = CAST(jr.Value AS VARCHAR(max)) From StaffBookingJobRole sbj Left Join Lookup jr ON sbj.JobRoleID = jr.LookupID Where sbj.StaffCalendarID = sc.StaffCalendarID FOR JSON PATH)      
         ,'"},{"_":"',', '),'$[0]._'),     
 dc.FirstName + ' ' + dc.Surname as DepartmentContact,    
 ISNULL(p.JobCode,ISNULL(p.ProjectNum,'')) + ' ' + p.ProjectName as JobName,    
 Departments = JSON_VALUE(      
        REPLACE(      
         (Select _ = CAST(dp.Value AS VARCHAR(max)) From BookingDepartmentMapping BDM Left Join Lookup dp ON BDM.DepartmentID = dp.LookupID Where BDM.StaffCalendarID = sc.StaffCalendarID FOR JSON PATH)      
         ,'"},{"_":"',', '),'$[0]._'),    
 (select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')        
  +' '+ISNULL(Region,'')+' '+ISNULL(Country,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Address4,'')        
  from EntityAddress ja        
  where ja.EntityAddressID= sc.AddressID) as [Address],    
  sc.Description,    
  (select COUNT(*) from StaffBookingMapping where StaffCalendarID = sc.StaffCalendarID) as TotalStaff,    
  (CASE WHEN CAST(@BookedStatusID as int) = sc.StaffCalendarStatusID THEN 1 ELSE 0 END) as IsBooked,
  sc.DateCreated as CreatedDate
 from StaffCalendar sc    
 INNER JOIN #BaseBookings bb ON sc.StaffCalendarID = bb.StaffCalendarID -- Join with base bookings
 left join Entity e on sc.EntityID= e.EntityID    
 left join EntityContact ec on sc.EntityContactID = ec.EntityContactID    
 left join Lookup l on sc.StaffCalendarStatusID = l.LookupID    
 left join Lookup t on sc.StaffCalendarTypeID = t.LookupID  
 left join EntityContact dc on sc.DepartmentContactID = dc.EntityContactID    
 left join Projects p on sc.JobID= p.ProjectID    
 where 
    -- Apply status filter only at this stage
    (@Status is null or CharIndex(',' + convert(varchar,sc.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)    
    
 select @Count=COUNT(ts.StaffCalendarID) from #BookingList ts    
    
 --SP    
 select @Count [RowCount],ts.StaffCalendarID,ts.EntityID,ts.Company,ts.ContactName,ts.EntityContactID,ts.AssigneeWithImage,ts.StaffCalendarStatusID,ts.StatusName,    
 ts.StatusColor,ts.StaffCalendarType,ts.StaffCalendarTypeColor,ts.FromDate,ts.ToDate,ts.JobRole,ts.DepartmentContact,ts.JobName,    
 ts.Departments,ts.CompanyAddress,ts.Description,ts.TotalStaff, ts.CreatedDate    
 from #BookingList ts    
 order by    
 CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'    
    THEN ts.StaffCalendarID END ASC,    
    CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'    
    THEN ts.StaffCalendarID END DESC,    
 CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'    
    THEN ts.Company END ASC,    
    CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'    
    THEN ts.Company END DESC,    
 CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'    
    THEN ts.ContactName END ASC,    
    CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'    
    THEN ts.ContactName END DESC,    
 CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'    
    THEN ts.AssigneeWithImage END ASC,    
    CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'    
    THEN ts.AssigneeWithImage END DESC,    
 CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'    
    THEN ts.StatusName END ASC,    
    CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'    
    THEN ts.StatusName END DESC,    
 CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'    
    THEN ts.FromDate END ASC,    
    CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'    
    THEN ts.FromDate END DESC,    
 CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'    
    THEN ts.ToDate END ASC,    
    CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'    
    THEN ts.ToDate END DESC,    
    CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'    
    THEN ts.JobRole END ASC,    
    CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'    
    THEN ts.JobRole END DESC,    
    CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'    
    THEN ts.DepartmentContact END ASC,    
    CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'    
    THEN ts.DepartmentContact END DESC,    
    CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'    
    THEN ts.JobName END ASC,    
    CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'    
    THEN ts.JobName END DESC,    
    CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'    
    THEN ts.Departments END ASC,    
    CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'    
    THEN ts.Departments END DESC,    
    CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'    
    THEN ts.CompanyAddress END ASC,    
    CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'    
    THEN ts.CompanyAddress END DESC,    
    CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'    
    THEN ts.Description END ASC,    
    CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'    
    THEN ts.Description END DESC,    
    CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'    
    THEN ts.TotalStaff END ASC,    
    CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'    
    THEN ts.TotalStaff END DESC,    
 CASE WHEN @SortBy = 0    
    THEN ts.StaffCalendarID END DESC    
 OFFSET     @Start ROWS       -- skip 10 rows    
 FETCH NEXT @Length ROWS ONLY    
    
    
 --STATUS LIST    
 Declare @StatusViewColumn Table    
 (    
 StatusID int,    
 Color nvarchar(max),    
 Position int    
 )    
    
 insert into @StatusViewColumn    
 select StatusID,StatusColor,Position from StatusViewColumn    
 where UserID=@UserID and ClassType='BookingStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0    
    
 Declare @UserCount int=0    
 set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)    
 if @UserCount = 0    
 BEGIN    
 insert into @StatusViewColumn    
 select StatusID,StatusColor,Position from StatusViewColumn    
 where RoleID=@RoleID and ClassType='BookingStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0    
 END    
    
 -- UPDATED STATUS COUNTS: Use base bookings instead of filtered list
 select 
    SVC.StatusID,
    CONVERT(decimal(18,2), ISNULL(SUM(TotalStaff), 0)) as Value,
    lk.Value as Status,
    COUNT(bb.StaffCalendarID) as Count,
    REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,
    ISNULL(SVC.Position, 0) as Position 
 from @StatusViewColumn SVC
 INNER JOIN Lookup lk ON SVC.StatusID = lk.LookupID
 LEFT JOIN (
    SELECT sc.StaffCalendarID, sc.StaffCalendarStatusID, 
           (SELECT COUNT(*) FROM StaffBookingMapping WHERE StaffCalendarID = sc.StaffCalendarID) AS TotalStaff
    FROM StaffCalendar sc
    INNER JOIN #BaseBookings bb ON sc.StaffCalendarID = bb.StaffCalendarID
 ) bb ON SVC.StatusID = bb.StaffCalendarStatusID
 GROUP BY SVC.StatusID, lk.Value, SVC.Color, SVC.Position
 order by SVC.Position    
END
GO