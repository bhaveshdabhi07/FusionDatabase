SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_MACHINE_LIST]  
(@Start AS BIGINT,  
@Length AS BIGINT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@IsAdmin AS bit,  
@CompanyName AS Nvarchar(max),  
@Contact AS Nvarchar(max),  
@MachineIDs AS Nvarchar(max),  
@Computer as Nvarchar(max),  
@Machine as Nvarchar(max),  
@Description as Nvarchar(max),  
@Item as Nvarchar(max),  
@ResourceTypeList as Nvarchar(max),  
@StartDate as Datetime,  
@EndDate as Datetime,  
@MakeModel as Nvarchar(max),  
@Serial as Nvarchar(max),  
@JobDetails as Nvarchar(max),  
@StatusList as Nvarchar(max),  
@StaffMemberList as Nvarchar(max),  
@ProjectID as int,  
@IsLoanUnit as bit = 0,  
@Installed as bit = 0,
@IsRentedOut as bit = 0,
@Details as Nvarchar(max),  
@CurrentUserList as Nvarchar(max),  
@WarrentySupplierList as Nvarchar(max),  
@SupplierSentStartDate as Datetime,  
@SupplierSentEndDate as Datetime,  
@SupplierReceivedStartDate as Datetime,  
@SupplierReceivedEndDate as Datetime,  
@Scrapped as bit = 0,  
@EntityID as int = null,  
@PageName as varchar(50) = null,
@Additional1 as Nvarchar(max),
@Additional2 as Nvarchar(max),
@Additional3 as Nvarchar(max),
@Additional4 as Nvarchar(max),
@Additional5 as Nvarchar(max),
@Additional6 as Nvarchar(max),
@Additional7 as Nvarchar(max),
@Additional8 as Nvarchar(max),
@Additional9 as Nvarchar(max),
@Additional10 as Nvarchar(max),
@Additional11 as Nvarchar(max),
@Additional12 as Nvarchar(max),
@Additional13 as Nvarchar(max),
@Additional14 as Nvarchar(max),
@Additional15 as Nvarchar(max),
@DivisionList as Nvarchar(max)
)  
AS  
BEGIN  
--Created by : BHAVESH DABHI  
--Created date : 2019/11/13   
--Modified by : Hemendra  
--Last modified : 2025/09/22  
--Comments    :  Added Division Field &  filters
  
if @Length = -1 Set @Length = 9223372036854775807   
  
Declare @Count int=0  
Declare @IsClientUser bit=(select top 1 isnull(IsClientUser,'false') from Users where UserID=@UserID)
Declare @DefaultClient int=(select top 1 Default_Customer from Users where UserID=@UserID)
DECLARE @tblEntityIDs TABLE  
(  
 EntityID int  
)
IF @IsClientUser='true'
BEGIN
	Insert into @tblEntityIDs Values(@DefaultClient)
	Insert into @tblEntityIDs
	select ClientID from UserClientMapping where UserID=@UserID
END

IF OBJECT_ID(N'tempdb..#tblMachineIDs', 'U') IS NOT NULL BEGIN DROP TABLE #tblMachineIDs END  
CREATE TABLE #tblMachineIDs  
(  
 ID int Identity(1,1),  
 MachineID int  
)  
  
if(ISNULL(@JobDetails,'') != '')  
Begin  
       Insert into #tblMachineIDs(MachineID)  
       select jm.MachineID from JobMachine jm   
    join Projects p on jm.JOBID = p.ProjectID  
    left join Lookup s on p.ProjectStateID = s.LookupID  
    left join Lookup jt on p.ProjectTypeID = jt.LookupID  
    left join LinkLookup jst on p.ProjectSubTypeID = jst.LinkLookupID  
    where CAST(p.ProjectID as varchar(50)) LIKE '%'+@JobDetails+'%'  
    OR p.ProjectNotes LIKE '%'+@JobDetails+'%'  
    OR ISNULL(s.Value,'') LIKE '%'+@JobDetails+'%'  
    OR ISNULL(jt.Value,'') LIKE '%'+@JobDetails+'%'  
    OR ISNULL(jst.Value,'') LIKE '%'+@JobDetails+'%'  
End  
  
IF OBJECT_ID(N'tempdb..#MachineList', 'U') IS NOT NULL BEGIN DROP TABLE #MachineList END  
CREATE TABLE #MachineList  
(  
ID int Identity(1,1),  
MachineID int,  
[RowCount] int,  
EntityID int,  
Company varchar(5000),  
EntityContactID int,  
Contact varchar(5000),  
Computer varchar(5000),  
Serial varchar(5000),  
Description varchar(5000),  
StatusID int,  
Status varchar(5000),  
StatusColor varchar(10),  
MakeModel varchar(5000),  
Machine varchar(5000),  
CDNO varchar(5000),  
ItemName varchar(5000),  
AccStockResourceType varchar(5000),  
AccStockResourceSubType varchar(5000),  
InstallDate datetime,  
OS varchar(5000),  
OS_CD_KEY varchar(5000),  
CPU varchar(5000),  
RAM varchar(5000),  
HDD varchar(5000),  
Branch  varchar(5000),  
WarrantyExpire datetime,  
OfficeSuite varchar(5000),  
MSKey varchar(5000),  
Other1 varchar(5000),  
Other2 varchar(5000),  
Other3 varchar(5000),  
Other4 varchar(5000),  
IPAddress varchar(5000),  
RentalEndDate datetime,  
LinkUrl varchar(5000),  
IsMachineJob bit,  
IsLoanUnit bit,  
Installed bit,  
StaffMember nvarchar(max),  
StaffMemberImage nvarchar(max),  
DateReceived datetime,  
CurrentUserName nvarchar(max),  
CurrentUserImage nvarchar(max),  
DateCollected datetime,  
WarrentySupplier nvarchar(max),  
WarrentySupplierImage nvarchar(max),  
SupplierDateSent datetime,  
SupplierDateReceived datetime,  
Scrapped bit ,
IsRentedOut bit,
Additional1 nvarchar(255),  
Additional2 nvarchar(255),
Additional3 nvarchar(255),
Additional4 nvarchar(255),
Additional5 nvarchar(255),
Additional6 nvarchar(255),
Additional7 nvarchar(255),
Additional8 nvarchar(255), 
Additional9 nvarchar(255),
Additional10 nvarchar(255),
Additional11 nvarchar(255),
Additional12 nvarchar(255),
Additional13 nvarchar(255),
Additional14 nvarchar(255),
Additional15 nvarchar(255),
 DivisionName nvarchar(255),
 GPSLocation varchar(50)

)  
  
INSERT INTO #MachineList(MachineID,[RowCount],EntityID,Company,EntityContactID,Contact,Computer,Serial,Description,StatusID,Status,StatusColor,MakeModel,Machine,  
CDNO,ItemName,AccStockResourceType,AccStockResourceSubType,InstallDate,OS,OS_CD_KEY,CPU,RAM,HDD,Branch,WarrantyExpire,OfficeSuite,MSKey,Other1,  
Other2,Other3,Other4,IPAddress,RentalEndDate,LinkUrl,IsMachineJob,IsLoanUnit,Installed,StaffMember,StaffMemberImage,DateReceived,CurrentUserName,  
CurrentUserImage,DateCollected,WarrentySupplier,WarrentySupplierImage,SupplierDateSent,SupplierDateReceived,Scrapped,IsRentedOut,Additional1,Additional2,Additional3,
Additional4,Additional5,Additional6,Additional7,Additional8,Additional9
,Additional10,Additional11,Additional12,Additional13,Additional14,Additional15,DivisionName,GPSLocation
)  
SElect DISTINCT  
MD.MachineConfigID,  
0,  
E.EntityID,  
E.Company,  
EC.EntityContactID,  
EC.FirstName + ' ' + EC.Surname AS [Contact],  
MD.Framalink,  
MD.Serialno,  
MD.MachineDescription,  
MD.StatusID,  
LMD.Value AS [Status],  
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = MD.StatusID AND isListStatus = 1 AND ClassType = @PageName),    
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = MD.StatusID AND isListStatus = 1 AND ClassType = @PageName),'#000000')) as StatusColor,   
MM.Value as MakeModel,  
MD.MachineNumber,  
MD.CDNo,  
AST.StockCode,  
ST.Value AS AccStockResourceType,  
SST.Value as AccStockResourceSubType,  
MD.Instalationdate,  
MD.Licenceno,  
MD.CDNo as OS_CD_KEY,  
MD.Other5,  
MD.Other6,  
MD.Other8,  
MD.BranchName,  
MD.RMSDate,  
MD.Options,  
MD.InterfaceScale,  
MD.Other1,  
MD.Other2,  
MD.Other3,  
MD.Other4,  
MD.IPAddress,  
MD.Guaranteedate,  
MD.URL,  
(CASE WHEN JMC.cnt > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END),  
MD.IsLoanUnit,  
MD.Installed,  
sm.Firstname + ' ' + sm.Surname as StaffMember,  
sm.StaffPicture as StaffMemberImage,  
MD.DateReceived,  
cu.Firstname + ' ' + cu.Surname as CurrentUserName,  
cu.StaffPicture as CurrentUserImage,  
MD.DateCollected,  
ws.Value as WarrentySupplier,  
NULL as WarrentySupplierImage,  
MD.SupplierDateSent,  
MD.SupplierDateReceived,  
MD.Scrapped ,
MD.IsRentedOut,
md.Additional1,
md.Additional2,
md.Additional3,
md.Additional4,
md.Additional5,
md.Additional6,
md.Additional7,
md.Additional8, 
a9.Value as Additional9,
a10.Value as Additional10,
a11.Value as Additional11,
a12.Value as Additional12,
a13.Value  as Additional13,
a14.Value as Additional14,
a15.Value  as Additional15,
div.Value as DivisionName,
MD.GPSLocation
From MachineDetails MD  
Left Join Entity E  
ON MD.EntityID = E.EntityID  
Left Join EntityContact EC  
ON MD.EntityContactID = EC.EntityContactID  
Left Join Staff sm  
ON MD.StaffMemberID = sm.StaffID  
Left Join Staff cu  
ON MD.CurrentUserID = cu.StaffID  
Left Join Lookup ws  
ON MD.WarrentySupplierID = ws.LookupID  
Left Join Lookup LMD  
On MD.StatusID = LMD.LookupID  
Left Join AccStock AST  
ON MD.StockID = AST.StockID  
Left Join Lookup ST  
ON AST.StockType = ST.LookupID  
Left Join LinkLookup SST  
ON AST.SubTypeID = SST.LinkLookupID  
Left Join Lookup MM  
On MD.MachineMakeID = MM.LookupID  
Left Join (Select MachineID, COUNT(*) as cnt From JobMachine Group By MachineID) JMC  
ON MD.MachineConfigID = JMC.MachineID  
left join @tblEntityIDs UCM
on MD.EntityID=UCM.EntityID
Left Join Lookup a9 on a9.LookupID = md.Additional9  
Left Join Lookup a10 on a10.LookupID = md.Additional10  
Left Join Lookup a11 on a11.LookupID = md.Additional11  
Left Join Lookup a12 on a12.LookupID = md.Additional12 
Left Join Lookup a13 on a13.LookupID = md.Additional13  
Left Join Lookup a14 on a14.LookupID = md.Additional14 
Left Join Lookup a15 on a15.LookupID = md.Additional15  
Left Join Lookup div on div.LookupID = md.DivisionID 
where (@CompanyName IS NULL OR (E.Company+' - '+isnull(E.accountnum,'')) LIKE '%'+@CompanyName+'%')   
AND (@EntityID IS NULL OR MD.EntityID = @EntityID)  
AND (@Contact IS NULL OR (EC.FirstName +' ' +Ec.Surname) LIKE '%'+@Contact+'%')  
AND (@Computer IS NULL OR MD.Framalink LIKE '%'+@Computer+'%')  
AND (@Machine IS NULL OR MD.MachineNumber LIKE '%'+@Machine+'%')  
AND (@Description IS NULL OR MD.MachineDescription LIKE '%'+@Description+'%')  
AND (@Item IS NULL OR AST.StockCode LIKE '%'+@Item+'%')  
AND (@ResourceTypeList IS NULL OR CharIndex(',' + convert(varchar,AST.StockType) +',' ,  ',' + @ResourceTypeList + ',') > 0)  
AND (@StartDate IS NULL OR CAST(MD.RMSDate as DATE) >= CAST(@StartDate as DATE))  
AND (@EndDate IS NULL OR CAST(MD.RMSDate as DATE) <= CAST(@EndDate as DATE))  
AND (@SupplierSentStartDate IS NULL OR CAST(MD.SupplierDateSent as DATE) >= CAST(@SupplierSentStartDate as DATE))  
AND (@SupplierSentEndDate IS NULL OR CAST(MD.SupplierDateSent as DATE) <= CAST(@SupplierSentEndDate as DATE))  
AND (@SupplierReceivedStartDate IS NULL OR CAST(MD.SupplierDateReceived as DATE) >= CAST(@SupplierReceivedStartDate as DATE))  
AND (@SupplierReceivedEndDate IS NULL OR CAST(MD.SupplierDateReceived as DATE) <= CAST(@SupplierReceivedEndDate as DATE))  
AND (@MakeModel IS NULL OR MM.Value LIKE '%'+@MakeModel+'%')  
AND (@Serial IS NULL OR MD.Serialno LIKE '%'+@Serial+'%')  
AND (@StatusList IS NULL OR CharIndex(',' + convert(varchar,MD.StatusID) +',' ,  ',' + @StatusList + ',') > 0)  
AND (@MachineIDs IS NULL OR CharIndex(',' + convert(varchar,MD.MachineConfigID) +',' ,  ',' + @MachineIDs + ',') > 0)  
AND (@StaffMemberList IS NULL OR CharIndex(',' + convert(varchar,md.StaffMemberID) +',' ,  ',' + @StaffMemberList + ',') > 0)  
AND (@CurrentUserList IS NULL OR CharIndex(',' + convert(varchar,md.CurrentUserID) +',' ,  ',' + @CurrentUserList + ',') > 0)  
AND (@WarrentySupplierList IS NULL OR CharIndex(',' + convert(varchar,md.WarrentySupplierID) +',' ,  ',' + @WarrentySupplierList + ',') > 0)  
AND (@ProjectID IS NULL OR md.ProjectID = @ProjectID)  
AND (@JobDetails IS NULL OR MD.MachineConfigID IN (select MachineID from #tblMachineIDs))  
AND (@IsLoanUnit = 0 OR (@IsLoanUnit = 1 AND ISNULL(MD.IsLoanUnit,0) = 1))  
AND (@Installed = 0 OR (@Installed = 1 AND ISNULL(MD.Installed,0) = 1))  
AND (@Scrapped = 0 OR (@Scrapped = 1 AND ISNULL(MD.Scrapped,0) = 1))  
AND (@IsRentedOut = 0 OR (@IsRentedOut = 1 AND ISNULL(MD.IsRentedOut,0) = 1))
AND (@Details IS NULL OR E.Company LIKE '%'+@Details+'%' OR (EC.FirstName +' ' +Ec.Surname) LIKE '%'+@Details+'%' OR MD.Framalink LIKE '%'+@Details+'%'  
OR MD.MachineNumber LIKE '%'+@Details+'%'OR MD.MachineDescription LIKE '%'+@Details+'%' OR AST.StockCode LIKE '%'+@Details+'%' OR MM.Value LIKE '%'+@Details+'%'  
OR MD.Serialno LIKE '%'+@Details+'%' OR MD.Licenceno LIKE '%'+@Details+'%' OR MD.CDNo LIKE '%'+@Details+'%' OR MD.Notes LIKE '%'+@Details+'%'  
OR MD.IPAddress LIKE '%'+@Details+'%' OR MD.InterfaceScale LIKE '%'+@Details+'%' OR MD.Options LIKE '%'+@Details+'%')
AND (@IsAdmin=1 OR @IsClientUser!=1 OR (UCM.EntityID is not null))
AND  (@Additional1 IS NULL OR md.Additional1 LIKE '%'+@Additional1+'%') 
AND  (@Additional2 IS NULL OR md.Additional2 LIKE '%'+@Additional2+'%')
AND  (@Additional3 IS NULL OR md.Additional3 LIKE '%'+@Additional3+'%')
AND  (@Additional4 IS NULL OR md.Additional4 LIKE '%'+@Additional4+'%')
AND  (@Additional5 IS NULL OR md.Additional5 LIKE '%'+@Additional5+'%')
AND  (@Additional6 IS NULL OR md.Additional6 LIKE '%'+@Additional6+'%')
AND  (@Additional7 IS NULL OR md.Additional7 LIKE '%'+@Additional7+'%')
AND  (@Additional8 IS NULL OR md.Additional8 LIKE '%'+@Additional8+'%')
AND (@Additional9 IS NULL OR CharIndex(',' + convert(varchar,a9.LookupID) +',' ,  ',' + @Additional9 + ',') > 0) 
AND (@Additional10 IS NULL OR CharIndex(',' + convert(varchar,a10.LookupID) +',' ,  ',' + @Additional10 + ',') > 0)
AND (@Additional11 IS NULL OR CharIndex(',' + convert(varchar,a11.LookupID) +',' ,  ',' + @Additional11 + ',') > 0) 
AND (@Additional12 IS NULL OR CharIndex(',' + convert(varchar,a12.LookupID) +',' ,  ',' + @Additional12 + ',') > 0) 
AND (@Additional13 IS NULL OR CharIndex(',' + convert(varchar,a13.LookupID) +',' ,  ',' + @Additional13 + ',') > 0) 
AND (@Additional14 IS NULL OR CharIndex(',' + convert(varchar,a14.LookupID) +',' ,  ',' + @Additional14 + ',') > 0) 
AND (@Additional15 IS NULL OR CharIndex(',' + convert(varchar,a15.LookupID) +',' ,  ',' + @Additional15 + ',') > 0) 
AND (@DivisionList IS NULL OR CharIndex(',' + convert(varchar,md.DivisionID) +',' ,  ',' + @DivisionList + ',') > 0)  
set @Count = (select COUNT(MachineID) from #MachineList)  
  
update #MachineList  
set [RowCount] = @Count  
  
  
  
select * from #MachineList q  
order by  
CASE WHEN @SortBy = 0 AND @SortOrder is null  
THEN MachineID END DESC,  
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'  
THEN Company END ASC,  
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'  
THEN Company END DESC,  
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'  
THEN Contact END ASC,  
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'  
THEN Contact END DESC,  
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'  
THEN Computer END ASC,  
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'  
THEN Computer END DESC,  
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'  
THEN Serial END ASC,  
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'  
THEN Serial END DESC,  
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'  
THEN Machine END ASC,  
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'  
THEN Machine END DESC,  
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'  
THEN MakeModel END ASC,  
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'  
THEN MakeModel END DESC,  
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'  
THEN Description END ASC,  
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'  
THEN Description END DESC,  
CASE WHEN @SortBy = 8 AND @SortOrder = 'asc'  
THEN OS END ASC,  
  CASE WHEN @SortBy = 8 AND @SortOrder = 'desc'  
THEN OS END DESC,  
CASE WHEN @SortBy = 9 AND @SortOrder = 'asc'  
THEN OS_CD_KEY END ASC,  
  CASE WHEN @SortBy = 9 AND @SortOrder = 'desc'  
THEN OS_CD_KEY END DESC,  
CASE WHEN @SortBy = 10 AND @SortOrder = 'asc'  
THEN ItemName END ASC,  
  CASE WHEN @SortBy = 10 AND @SortOrder = 'desc'  
THEN ItemName END DESC,  
CASE WHEN @SortBy = 11 AND @SortOrder = 'asc'  
THEN InstallDate END ASC,  
  CASE WHEN @SortBy = 11 AND @SortOrder = 'desc'  
THEN InstallDate END DESC,  
CASE WHEN @SortBy = 12 AND @SortOrder = 'asc'  
THEN WarrantyExpire END ASC,  
  CASE WHEN @SortBy = 12 AND @SortOrder = 'desc'  
THEN WarrantyExpire END DESC,  
CASE WHEN @SortBy = 13 AND @SortOrder = 'asc'  
THEN RentalEndDate END ASC,  
  CASE WHEN @SortBy = 13 AND @SortOrder = 'desc'  
THEN RentalEndDate END DESC,  
CASE WHEN @SortBy = 14 AND @SortOrder = 'asc'  
THEN IPAddress END ASC,  
  CASE WHEN @SortBy = 14 AND @SortOrder = 'desc'  
THEN IPAddress END DESC,  
CASE WHEN @SortBy = 15 AND @SortOrder = 'asc'  
THEN Branch END ASC,  
  CASE WHEN @SortBy = 15 AND @SortOrder = 'desc'  
THEN Branch END DESC,  
CASE WHEN @SortBy = 16 AND @SortOrder = 'asc'  
THEN LinkUrl END ASC,  
  CASE WHEN @SortBy = 16 AND @SortOrder = 'desc'  
THEN LinkUrl END DESC,  
CASE WHEN @SortBy = 17 AND @SortOrder = 'asc'  
THEN CPU END ASC,  
CASE WHEN @SortBy = 17 AND @SortOrder = 'desc'  
THEN CPU END DESC,  
CASE WHEN @SortBy = 18 AND @SortOrder = 'asc'  
THEN RAM END ASC,  
CASE WHEN @SortBy = 18 AND @SortOrder = 'desc'  
THEN RAM END DESC,  
CASE WHEN @SortBy = 19 AND @SortOrder = 'asc'  
THEN HDD END ASC,  
CASE WHEN @SortBy = 19 AND @SortOrder = 'desc'  
THEN HDD END DESC,  
CASE WHEN @SortBy = 20 AND @SortOrder = 'asc'  
THEN OfficeSuite END ASC,  
  CASE WHEN @SortBy = 20 AND @SortOrder = 'desc'  
THEN OfficeSuite END DESC,  
CASE WHEN @SortBy = 21 AND @SortOrder = 'asc'  
THEN MSKey END ASC,  
  CASE WHEN @SortBy = 21 AND @SortOrder = 'desc'  
THEN MSKey END DESC,  
CASE WHEN @SortBy = 22 AND @SortOrder = 'asc'  
THEN Other1 END ASC,  
  CASE WHEN @SortBy = 22 AND @SortOrder = 'desc'  
THEN Other1 END DESC,  
CASE WHEN @SortBy = 23 AND @SortOrder = 'asc'  
THEN Other2 END ASC,  
  CASE WHEN @SortBy = 23 AND @SortOrder = 'desc'  
THEN Other2 END DESC,  
CASE WHEN @SortBy = 24 AND @SortOrder = 'asc'  
THEN Other3 END ASC,  
  CASE WHEN @SortBy = 24 AND @SortOrder = 'desc'  
THEN Other3 END DESC,  
CASE WHEN @SortBy = 25 AND @SortOrder = 'asc'  
THEN Other4 END ASC,  
  CASE WHEN @SortBy = 25 AND @SortOrder = 'desc'  
THEN Other4 END DESC,  
CASE WHEN @SortBy = 26 AND @SortOrder = 'asc'  
THEN AccStockResourceType END ASC,  
  CASE WHEN @SortBy = 26 AND @SortOrder = 'desc'  
THEN AccStockResourceType END DESC,  
CASE WHEN @SortBy = 27 AND @SortOrder = 'asc'  
THEN AccStockResourceSubType END ASC,  
  CASE WHEN @SortBy = 27 AND @SortOrder = 'desc'  
THEN AccStockResourceSubType END DESC,  
CASE WHEN @SortBy = 28 AND @SortOrder = 'asc'  
THEN MachineID END ASC,  
  CASE WHEN @SortBy = 28 AND @SortOrder = 'desc'  
THEN MachineID END DESC,  
CASE WHEN @SortBy = 29 AND @SortOrder = 'asc'  
THEN MachineID END ASC,  
  CASE WHEN @SortBy = 29 AND @SortOrder = 'desc'  
THEN MachineID END DESC,  
CASE WHEN @SortBy = 30 AND @SortOrder = 'asc'  
THEN Status END ASC,  
  CASE WHEN @SortBy = 30 AND @SortOrder = 'desc'  
THEN Status END DESC,  
CASE WHEN @SortBy = 31 AND @SortOrder = 'asc'  
THEN IsLoanUnit END ASC,  
  CASE WHEN @SortBy = 31 AND @SortOrder = 'desc'  
THEN IsLoanUnit END DESC,  
CASE WHEN @SortBy = 32 AND @SortOrder = 'asc'  
THEN Installed END ASC,  
  CASE WHEN @SortBy = 32 AND @SortOrder = 'desc'  
THEN Installed END DESC,  
CASE WHEN @SortBy = 33 AND @SortOrder = 'asc'  
THEN MachineID END ASC,  
  CASE WHEN @SortBy = 33 AND @SortOrder = 'desc'  
THEN MachineID END DESC,  
CASE WHEN @SortBy = 34 AND @SortOrder = 'asc'  
THEN WarrantyExpire END ASC,  
  CASE WHEN @SortBy = 34 AND @SortOrder = 'desc'  
THEN WarrantyExpire END DESC,  
CASE WHEN @SortBy = 35 AND @SortOrder = 'asc'  
THEN RentalEndDate END ASC,  
  CASE WHEN @SortBy = 35 AND @SortOrder = 'desc'  
THEN RentalEndDate END DESC,  
CASE WHEN @SortBy = 36 AND @SortOrder = 'asc'  
THEN StaffMember END ASC,  
  CASE WHEN @SortBy = 36 AND @SortOrder = 'desc'  
THEN StaffMember END DESC,  
CASE WHEN @SortBy = 37 AND @SortOrder = 'asc'  
THEN DateReceived END ASC,  
  CASE WHEN @SortBy = 37 AND @SortOrder = 'desc'  
THEN DateReceived END DESC,  
CASE WHEN @SortBy = 38 AND @SortOrder = 'asc'  
THEN CurrentUserName END ASC,  
  CASE WHEN @SortBy = 38 AND @SortOrder = 'desc'  
THEN CurrentUserName END DESC,  
CASE WHEN @SortBy = 39 AND @SortOrder = 'asc'  
THEN DateCollected END ASC,  
  CASE WHEN @SortBy = 39 AND @SortOrder = 'desc'  
THEN DateCollected END DESC,  
CASE WHEN @SortBy = 40 AND @SortOrder = 'asc'  
THEN WarrentySupplier END ASC,  
  CASE WHEN @SortBy = 40 AND @SortOrder = 'desc'  
THEN WarrentySupplier END DESC,  
CASE WHEN @SortBy = 41 AND @SortOrder = 'asc'  
THEN SupplierDateSent END ASC,  
  CASE WHEN @SortBy = 41 AND @SortOrder = 'desc'  
THEN SupplierDateSent END DESC,  
CASE WHEN @SortBy = 42 AND @SortOrder = 'asc'  
THEN SupplierDateReceived END ASC,  
  CASE WHEN @SortBy = 42 AND @SortOrder = 'desc'  
THEN SupplierDateReceived END DESC,  
CASE WHEN @SortBy = 45 AND @SortOrder = 'asc'  
	THEN Additional1 END ASC,  
CASE WHEN @SortBy = 45 AND @SortOrder = 'desc'  
	THEN Additional1 END DESC, 
CASE WHEN @SortBy = 46 AND @SortOrder = 'asc'  
	THEN Additional2 END ASC,  
CASE WHEN @SortBy = 46 AND @SortOrder = 'desc'  
	THEN Additional2 END DESC, 
CASE WHEN @SortBy = 47 AND @SortOrder = 'asc'  
	THEN Additional3 END ASC,  
CASE WHEN @SortBy = 47 AND @SortOrder = 'desc'  
	THEN Additional3 END DESC, 
CASE WHEN @SortBy = 48 AND @SortOrder = 'asc'  
	THEN Additional4 END ASC,  
CASE WHEN @SortBy = 48 AND @SortOrder = 'desc'  
	THEN Additional4 END DESC, 
CASE WHEN @SortBy = 49 AND @SortOrder = 'asc'  
	THEN Additional5 END ASC,  
CASE WHEN @SortBy = 49 AND @SortOrder = 'desc'  
	THEN Additional5 END DESC, 
CASE WHEN @SortBy = 50 AND @SortOrder = 'asc'  
	THEN Additional6 END ASC,  
CASE WHEN @SortBy = 50 AND @SortOrder = 'desc'  
	THEN Additional6 END DESC,
CASE WHEN @SortBy = 51 AND @SortOrder = 'asc'  
	THEN Additional7 END ASC,  
CASE WHEN @SortBy = 51 AND @SortOrder = 'desc'  
	THEN Additional7 END DESC,
CASE WHEN @SortBy = 52 AND @SortOrder = 'asc'  
	THEN Additional8 END ASC,  
CASE WHEN @SortBy = 52 AND @SortOrder = 'desc'  
	THEN Additional8 END DESC,
CASE WHEN @SortBy = 53 AND @SortOrder = 'asc'  
	THEN Additional9 END ASC,  
CASE WHEN @SortBy = 53 AND @SortOrder = 'desc'  
	THEN Additional9 END DESC,
CASE WHEN @SortBy = 55 AND @SortOrder = 'asc'  
	THEN Additional10 END ASC,  
CASE WHEN @SortBy = 55 AND @SortOrder = 'desc'  
	THEN Additional10 END DESC,
CASE WHEN @SortBy = 56 AND @SortOrder = 'asc'  
	THEN Additional11 END ASC,  
CASE WHEN @SortBy = 56 AND @SortOrder = 'desc'  
	THEN Additional11 END DESC,
CASE WHEN @SortBy = 57 AND @SortOrder = 'asc'  
	THEN Additional12 END ASC,  
CASE WHEN @SortBy = 57 AND @SortOrder = 'desc'  
	THEN Additional12 END DESC,
CASE WHEN @SortBy = 58 AND @SortOrder = 'asc'  
	THEN Additional13 END ASC,  
CASE WHEN @SortBy = 58 AND @SortOrder = 'desc'  
	THEN Additional13 END DESC,
CASE WHEN @SortBy = 59 AND @SortOrder = 'asc'  
	THEN Additional14 END ASC,  
CASE WHEN @SortBy = 59 AND @SortOrder = 'desc'  
	THEN Additional14 END DESC,
CASE WHEN @SortBy = 60 AND @SortOrder = 'asc'  
	THEN Additional15 END ASC,  
CASE WHEN @SortBy = 60 AND @SortOrder = 'desc'  
	THEN Additional15 END DESC
OFFSET     @Start ROWS       -- skip 10 rows  
FETCH NEXT @Length ROWS ONLY  
  
  
  
Declare @StatusViewColumn Table  
(  
StatusID int,  
Color nvarchar(max),  
Position int  
)  
  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where UserID=@UserID and ClassType=@PageName and isListStatus=1 AND ISNULL(isHidden,0) = 0  
  
Declare @UserCount int=0  
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
if @UserCount = 0  
BEGIN  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where RoleID=@RoleID and ClassType=@PageName and isListStatus=1 AND ISNULL(isHidden,0) = 0  
END  
  
select SL.StatusID,  
CONVERT(decimal(18,2),0) as Value,  
SL.Status as Status,ISNULL(SLCOUNT.Count, 0) as Count,  
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from   
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='MachineStatus'  
) SL  
JOIN @StatusViewColumn SVC  
ON SL.StatusID = SVC.StatusID  
lEFT JOIN   
(Select Count(m.MachineID) as Count  
,m.Status as Status   
from #MachineList m  
Group by Status)  
 SLCOUNT  
ON SL.Status  COLLATE DATABASE_DEFAULT = SLCOUNT.Status   COLLATE DATABASE_DEFAULT
order by SVC.Position  
END
GO