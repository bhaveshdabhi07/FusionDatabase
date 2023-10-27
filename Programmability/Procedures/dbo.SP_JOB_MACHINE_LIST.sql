SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JOB_MACHINE_LIST]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@EntityID int= null,
@JobID int= null,
@MachineIDs as Nvarchar(max)= null,
@BasicData as Nvarchar(max) = null,
@IsLoanUnit as bit = null
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2019/11/15	
--Modified by : Bhavesh Dabhi	
--Last modified : 2020/05/21
--Comments    : Added Additional7 in list

if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

IF OBJECT_ID(N'tempdb..#MachineList', 'U') IS NOT NULL BEGIN DROP TABLE #MachineList END

CREATE TABLE #MachineList
(
ID int IDENTITY(1,1),
JobMachineID int,
ConfigID int,
Company int,
CompanyName varchar(5000),
[RowCount] int,
ComputerName varchar(5000),
SerialNumber varchar(5000),
Description varchar(5000),
StatusName varchar(5000),
MakeModel varchar(5000),
MachineNumber varchar(5000),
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
Specifications nvarchar(max),
Additional7 nvarchar(max),
IsLoanUnit bit,
Installed bit,
StaffMember nvarchar(max),
StaffMemberImage nvarchar(max),
DateReceived datetime,
CurrentUserName nvarchar(max),
CurrentUserImage nvarchar(max),
DateCollected datetime,
StaffMemberID int,
CurrentUser int,
WarrentySupplierID int,
WarrentySupplier nvarchar(max),
WarrentySupplierImage nvarchar(max),
SupplierDateSent datetime,
SupplierDateReceived datetime,
Scrapped bit,
Container nvarchar(max)
)

INSERT INTO #MachineList
SElect DISTINCT
jm.JobMachineID,
MD.MachineConfigID,
MD.EntityID,
E.Company,
0,
MD.Framalink,
MD.Serialno,
MD.MachineDescription,
LMD.Value AS [Status],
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
AST.Specifications,
AST.Additional7,
MD.IsLoanUnit,
MD.Installed,
sm.Firstname + ' ' + sm.Surname as StaffMember,
sm.StaffPicture as StaffMemberImage,
MD.DateReceived,
cu.Firstname + ' ' + cu.Surname as CurrentUserName,
cu.StaffPicture as CurrentUserImage,
MD.DateCollected,
MD.StaffMemberID,
MD.CurrentUserID as CurrentUser,
MD.WarrentySupplierID,
ws.Firstname + ' ' + ws.Surname as WarrentySupplier,
ws.StaffPicture as WarrentySupplierImage,
MD.SupplierDateSent,
MD.SupplierDateReceived,
MD.Scrapped,
LL.Value as Container
From MachineDetails MD
left JOIN JobMachine jm on MD.MachineConfigID = jm.MachineID AND jm.JOBID = @JobID
Left Join Entity E
ON MD.EntityID = E.EntityID
Left Join EntityContact EC
ON MD.EntityContactID = EC.EntityContactID
Left Join Staff sm
ON MD.StaffMemberID = sm.StaffID
Left Join Staff cu
ON MD.CurrentUserID = cu.StaffID
Left Join Staff ws
ON MD.WarrentySupplierID = ws.StaffID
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
Left Join LinkLookup LL
On MD.ContainerID = LL.LinkLookupID
where
((@JobID IS NULL AND @MachineIDs IS NULL) OR (jm.JOBID = @JobID OR (@MachineIDs IS NOT NULL AND CharIndex(',' + convert(varchar,MD.MachineConfigID) +',' ,  ',' + @MachineIDs + ',') > 0 )))
AND (@BasicData IS NULL OR E.Company LIKE '%' + @BasicData + '%' OR EC.FirstName LIKE '%' + @BasicData + '%' OR EC.Surname LIKE '%' + @BasicData + '%'
 OR AST.StockCode LIKE '%' + @BasicData + '%' OR MD.MachineNumber LIKE '%' + @BasicData + '%' OR MD.MachineDescription LIKE '%' + @BasicData + '%'
  OR MD.Serialno LIKE '%' + @BasicData + '%')
AND (ISNULL(@IsLoanUnit,0) = 0 OR (ISNULL(@IsLoanUnit,0) = 1 AND ISNULL(MD.IsLoanUnit,0) = 1))


set @Count = (select COUNT(ConfigID) from #MachineList)

update #MachineList
set [RowCount] = @Count

select * from #MachineList q
order by
CASE WHEN @SortBy = 0 AND @SortOrder is null
THEN ConfigID END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'
THEN Description END ASC,
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'
THEN Description END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'
THEN MakeModel END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN MakeModel END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN SerialNumber END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN SerialNumber END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN OS END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN OS END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'
THEN CDNO END ASC,
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'
THEN CDNO END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'
THEN StatusName END ASC,
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'
THEN StatusName END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'
THEN ItemName END ASC,
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'
THEN ItemName END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'asc'
THEN InstallDate END ASC,
  CASE WHEN @SortBy = 8 AND @SortOrder = 'desc'
THEN InstallDate END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'asc'
THEN WarrantyExpire END ASC,
  CASE WHEN @SortBy = 9 AND @SortOrder = 'desc'
THEN WarrantyExpire END DESC,
CASE WHEN @SortBy = 10 AND @SortOrder = 'asc'
THEN RentalEndDate END ASC,
  CASE WHEN @SortBy = 10 AND @SortOrder = 'desc'
THEN RentalEndDate END DESC,
CASE WHEN @SortBy = 11 AND @SortOrder = 'asc'
THEN IPAddress END ASC,
  CASE WHEN @SortBy = 11 AND @SortOrder = 'desc'
THEN IPAddress END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'asc'
THEN Branch END ASC,
  CASE WHEN @SortBy = 12 AND @SortOrder = 'desc'
THEN Branch END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'asc'
THEN LinkUrl END ASC,
  CASE WHEN @SortBy = 13 AND @SortOrder = 'desc'
THEN LinkUrl END DESC,
CASE WHEN @SortBy = 14 AND @SortOrder = 'asc'
THEN ComputerName END ASC,
  CASE WHEN @SortBy = 14 AND @SortOrder = 'desc'
THEN ComputerName END DESC,
CASE WHEN @SortBy = 15 AND @SortOrder = 'asc'
THEN MachineNumber END ASC,
  CASE WHEN @SortBy = 15 AND @SortOrder = 'desc'
THEN MachineNumber END DESC,
CASE WHEN @SortBy = 16 AND @SortOrder = 'asc'
THEN CPU END ASC,
  CASE WHEN @SortBy = 16 AND @SortOrder = 'desc'
THEN CPU END DESC,
CASE WHEN @SortBy = 17 AND @SortOrder = 'asc'
THEN RAM END ASC,
CASE WHEN @SortBy = 17 AND @SortOrder = 'desc'
THEN RAM END DESC,
CASE WHEN @SortBy = 18 AND @SortOrder = 'asc'
THEN HDD END ASC,
CASE WHEN @SortBy = 18 AND @SortOrder = 'desc'
THEN HDD END DESC,
CASE WHEN @SortBy = 19 AND @SortOrder = 'asc'
THEN OfficeSuite END ASC,
CASE WHEN @SortBy = 19 AND @SortOrder = 'desc'
THEN OfficeSuite END DESC,
CASE WHEN @SortBy = 20 AND @SortOrder = 'asc'
THEN MSKey END ASC,
  CASE WHEN @SortBy = 20 AND @SortOrder = 'desc'
THEN MSKey END DESC,
CASE WHEN @SortBy = 21 AND @SortOrder = 'asc'
THEN Other1 END ASC,
  CASE WHEN @SortBy = 21 AND @SortOrder = 'desc'
THEN Other1 END DESC,
CASE WHEN @SortBy = 22 AND @SortOrder = 'asc'
THEN Other2 END ASC,
  CASE WHEN @SortBy = 22 AND @SortOrder = 'desc'
THEN Other2 END DESC,
CASE WHEN @SortBy = 23 AND @SortOrder = 'asc'
THEN Other3 END ASC,
  CASE WHEN @SortBy = 23 AND @SortOrder = 'desc'
THEN Other3 END DESC,
CASE WHEN @SortBy = 24 AND @SortOrder = 'asc'
THEN Other4 END ASC,
  CASE WHEN @SortBy = 24 AND @SortOrder = 'desc'
THEN Other4 END DESC,
CASE WHEN @SortBy = 25 AND @SortOrder = 'asc'
THEN AccStockResourceType END ASC,
  CASE WHEN @SortBy = 25 AND @SortOrder = 'desc'
THEN AccStockResourceType END DESC,
CASE WHEN @SortBy = 26 AND @SortOrder = 'asc'
THEN AccStockResourceSubType END ASC,
  CASE WHEN @SortBy = 26 AND @SortOrder = 'desc'
THEN AccStockResourceSubType END DESC,
CASE WHEN @SortBy = 27 AND @SortOrder = 'asc'
THEN ConfigID END ASC,
  CASE WHEN @SortBy = 27 AND @SortOrder = 'desc'
THEN ConfigID END DESC,
CASE WHEN @SortBy = 28 AND @SortOrder = 'asc'
THEN ConfigID END ASC,
  CASE WHEN @SortBy = 28 AND @SortOrder = 'desc'
THEN ConfigID END DESC,
CASE WHEN @SortBy = 29 AND @SortOrder = 'asc'
THEN IsLoanUnit END ASC,
  CASE WHEN @SortBy = 29 AND @SortOrder = 'desc'
THEN IsLoanUnit END DESC,
CASE WHEN @SortBy = 30 AND @SortOrder = 'asc'
THEN Installed END ASC,
  CASE WHEN @SortBy = 30 AND @SortOrder = 'desc'
THEN Installed END DESC,
CASE WHEN @SortBy = 31 AND @SortOrder = 'asc'
THEN WarrantyExpire END ASC,
  CASE WHEN @SortBy = 31 AND @SortOrder = 'desc'
THEN WarrantyExpire END DESC,
CASE WHEN @SortBy = 32 AND @SortOrder = 'asc'
THEN RentalEndDate END ASC,
  CASE WHEN @SortBy = 32 AND @SortOrder = 'desc'
THEN RentalEndDate END DESC,
CASE WHEN @SortBy = 33 AND @SortOrder = 'asc'
THEN StaffMember END ASC,
  CASE WHEN @SortBy = 33 AND @SortOrder = 'desc'
THEN StaffMember END DESC,
CASE WHEN @SortBy = 34 AND @SortOrder = 'asc'
THEN DateReceived END ASC,
  CASE WHEN @SortBy = 34 AND @SortOrder = 'desc'
THEN DateReceived END DESC,
CASE WHEN @SortBy = 35 AND @SortOrder = 'asc'
THEN CurrentUserName END ASC,
  CASE WHEN @SortBy = 35 AND @SortOrder = 'desc'
THEN CurrentUserName END DESC,
CASE WHEN @SortBy = 36 AND @SortOrder = 'asc'
THEN DateCollected END ASC,
  CASE WHEN @SortBy = 36 AND @SortOrder = 'desc'
THEN DateCollected END DESC,
CASE WHEN @SortBy = 37 AND @SortOrder = 'asc'
THEN WarrentySupplier END ASC,
  CASE WHEN @SortBy = 37 AND @SortOrder = 'desc'
THEN WarrentySupplier END DESC,
CASE WHEN @SortBy = 38 AND @SortOrder = 'asc'
THEN SupplierDateSent END ASC,
  CASE WHEN @SortBy = 38 AND @SortOrder = 'desc'
THEN SupplierDateSent END DESC,
CASE WHEN @SortBy = 39 AND @SortOrder = 'asc'
THEN SupplierDateReceived END ASC,
  CASE WHEN @SortBy = 39 AND @SortOrder = 'desc'
THEN SupplierDateReceived END DESC,
CASE WHEN @SortBy = 40 AND @SortOrder = 'asc'
THEN Scrapped END ASC,
  CASE WHEN @SortBy = 40 AND @SortOrder = 'desc'
THEN Scrapped END DESC,
CASE WHEN @SortBy = 41 AND @SortOrder = 'asc'
THEN CompanyName END ASC,
  CASE WHEN @SortBy = 41 AND @SortOrder = 'desc'
THEN CompanyName END DESC,
CASE WHEN @SortBy = 42 AND @SortOrder = 'asc'
THEN Container END ASC,
  CASE WHEN @SortBy = 42 AND @SortOrder = 'desc'
THEN Container END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO