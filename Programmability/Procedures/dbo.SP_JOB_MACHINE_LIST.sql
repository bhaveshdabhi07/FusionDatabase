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
--Modified by : Freddy Schlechter
--Last modified : 2024/07/17
--Comments    : Added Additional fields to SP

--DECLARE @Start AS BIGINT = 0
--DECLARE @Length AS BIGINT = 10
--DECLARE @SortBy as int = 0
--DECLARE @SortOrder as Nvarchar(max) = N'ASC'
--DECLARE @EntityID int= 0
--DECLARE @JobID int= 33
--DECLARE @MachineIDs as Nvarchar(max)= null
--DECLARE @BasicData as Nvarchar(max) = null
--DECLARE @IsLoanUnit as bit = null


if @Length = -1 Set @Length = 9223372036854775807

Declare @Count int=0

SET @Count = 
(SElect 
	COUNT(MD.MachineConfigID)
From MachineDetails MD
left JOIN JobMachine jm on MD.MachineConfigID = jm.MachineID AND jm.JOBID = @JobID
Left Join Entity E
ON MD.EntityID = E.EntityID
Left Join EntityContact EC
ON MD.EntityContactID = EC.EntityContactID
Left Join AccStock AST
ON MD.StockID = AST.StockID
where
((@JobID IS NULL AND @MachineIDs IS NULL) OR (jm.JOBID = @JobID OR (@MachineIDs IS NOT NULL AND CharIndex(',' + convert(varchar,MD.MachineConfigID) +',' ,  ',' + @MachineIDs + ',') > 0 )))
AND (@BasicData IS NULL OR E.Company LIKE '%' + @BasicData + '%' OR EC.FirstName LIKE '%' + @BasicData + '%' OR EC.Surname LIKE '%' + @BasicData + '%'
OR AST.StockCode LIKE '%' + @BasicData + '%' OR MD.MachineNumber LIKE '%' + @BasicData + '%' OR MD.MachineDescription LIKE '%' + @BasicData + '%'
  OR MD.Serialno LIKE '%' + @BasicData + '%')
AND (ISNULL(@IsLoanUnit,0) = 0 OR (ISNULL(@IsLoanUnit,0) = 1 AND ISNULL(MD.IsLoanUnit,0) = 1)))


SElect 
jm.JobMachineID as JobMachineID,
MD.MachineConfigID as ConfigID,
MD.EntityID as Company,
E.Company as CompanyName,
@Count as [RowCount],
MD.Framalink as ComputerName,
MD.Serialno as SerialNumber,
MD.MachineDescription as Description,
LMD.Value AS StatusName,
MM.Value as MakeModel,
MD.MachineNumber as MachineNumber,
MD.CDNo as CDNO,
AST.StockCode as ItemName,
ST.Value AS AccStockResourceType,
SST.Value as AccStockResourceSubType,
MD.Instalationdate as InstallDate,
MD.Licenceno as OS,
MD.CDNo as OS_CD_KEY,
MD.Other5 as CPU,
MD.Other6 as RAM,
MD.Other8 as HDD,
MD.BranchName as Branch,
MD.RMSDate as WarrantyExpire,
MD.Options as OfficeSuite,
MD.InterfaceScale as MSKey,
MD.Other1 as Other1,
MD.Other2 as Other2,
MD.Other3 as Other3,
MD.Other4 as Other4,
MD.IPAddress as IPAddress,
MD.Guaranteedate as RentalEndDate,
MD.URL as LinkUrl,
AST.Specifications as Specifications,
AST.Additional7 as Additional7,
MD.IsLoanUnit as IsLoanUnit,
MD.Installed as Installed,
sm.Firstname + ' ' + sm.Surname as StaffMember,
sm.StaffPicture as StaffMemberImage,
MD.DateReceived,
cu.Firstname + ' ' + cu.Surname as CurrentUserName,
cu.StaffPicture as CurrentUserImage,
MD.DateCollected as DateCollected,
MD.StaffMemberID as StaffMemberID,
MD.CurrentUserID as CurrentUser,
MD.WarrentySupplierID as WarrentySupplierID,
ws.Firstname + ' ' + ws.Surname as WarrentySupplier,
ws.StaffPicture as WarrentySupplierImage,
MD.SupplierDateSent,
MD.SupplierDateReceived,
MD.Scrapped,
LL.Value as Container,
jm.JobMachineStatusID,
jms.Value as JobMachineStatus,
ISNULL(jms.Colour,'#000000') as JobMachineStatusColor,
MD.Additional1 as [MachineAdditional1],
MD.Additional2 as [MachineAdditional2],
MD.Additional3 as [MachineAdditional3],
MD.Additional4 as [MachineAdditional4],
MD.Additional5 as [MachineAdditional5],
MD.Additional6 as [MachineAdditional6],
MD.Additional7 as [MachineAdditional7],
MD.Additional8 as [MachineAdditional8],
ADD9.Value as [MachineAdditional9],
ADD10.Value as [MachineAdditional10],
ADD11.Value as [MachineAdditional11],
ADD12.Value as [MachineAdditional12],
ADD13.Value as [MachineAdditional13],
ADD14.Value as [MachineAdditional14],
ADD15.Value as [MachineAdditional15]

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
Left Join Lookup jms
On jm.JobMachineStatusID = jms.LookupID
Left Join (Select LookupID, Value From Lookup where Class = 'MachineAdditional9') ADD9
ON MD.Additional9 = ADD9.LookupID
Left Join (Select LookupID, Value From Lookup where Class = 'MachineAdditional10') ADD10
ON MD.Additional10 = ADD10.LookupID
Left Join (Select LookupID, Value From Lookup where Class = 'MachineAdditional11') ADD11
ON MD.Additional11 = ADD11.LookupID
Left Join (Select LookupID, Value From Lookup where Class = 'MachineAdditional12') ADD12
ON MD.Additional12 = ADD12.LookupID
Left Join (Select LookupID, Value From Lookup where Class = 'MachineAdditional13') ADD13
ON MD.Additional13 = ADD13.LookupID
Left Join (Select LookupID, Value From Lookup where Class = 'MachineAdditional14') ADD14
ON MD.Additional14 = ADD14.LookupID
Left Join (Select LookupID, Value From Lookup where Class = 'MachineAdditional15') ADD15
ON MD.Additional15 = ADD15.LookupID
where
((@JobID IS NULL AND @MachineIDs IS NULL) OR (jm.JOBID = @JobID OR (@MachineIDs IS NOT NULL AND CharIndex(',' + convert(varchar,MD.MachineConfigID) +',' ,  ',' + @MachineIDs + ',') > 0 )))
AND (@BasicData IS NULL OR E.Company LIKE '%' + @BasicData + '%' OR EC.FirstName LIKE '%' + @BasicData + '%' OR EC.Surname LIKE '%' + @BasicData + '%'
OR AST.StockCode LIKE '%' + @BasicData + '%' OR MD.MachineNumber LIKE '%' + @BasicData + '%' OR MD.MachineDescription LIKE '%' + @BasicData + '%'
  OR MD.Serialno LIKE '%' + @BasicData + '%')
AND (ISNULL(@IsLoanUnit,0) = 0 OR (ISNULL(@IsLoanUnit,0) = 1 AND ISNULL(MD.IsLoanUnit,0) = 1))
order by
CASE WHEN @SortBy = 0 AND @SortOrder is null
THEN MD.MachineConfigID END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'
THEN MD.MachineDescription END ASC,
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'
THEN MD.MachineDescription END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'
THEN MM.Value END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN MM.Value END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN MD.Serialno END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN MD.Serialno END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN MD.Licenceno END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN MD.Licenceno END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'
THEN MD.CDNo END ASC,
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'
THEN MD.CDNo END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'
THEN LMD.Value END ASC,
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'
THEN LMD.Value END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'
THEN AST.StockCode END ASC,
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'
THEN AST.StockCode END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'asc'
THEN MD.Instalationdate END ASC,
  CASE WHEN @SortBy = 8 AND @SortOrder = 'desc'
THEN MD.Instalationdate END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'asc'
THEN MD.RMSDate END ASC,
  CASE WHEN @SortBy = 9 AND @SortOrder = 'desc'
THEN MD.RMSDate END DESC,
CASE WHEN @SortBy = 10 AND @SortOrder = 'asc'
THEN MD.Guaranteedate END ASC,
  CASE WHEN @SortBy = 10 AND @SortOrder = 'desc'
THEN MD.Guaranteedate END DESC,
CASE WHEN @SortBy = 11 AND @SortOrder = 'asc'
THEN MD.IPAddress END ASC,
  CASE WHEN @SortBy = 11 AND @SortOrder = 'desc'
THEN MD.IPAddress END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'asc'
THEN MD.BranchName END ASC,
  CASE WHEN @SortBy = 12 AND @SortOrder = 'desc'
THEN MD.BranchName END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'asc'
THEN MD.URL END ASC,
  CASE WHEN @SortBy = 13 AND @SortOrder = 'desc'
THEN MD.URL END DESC,
CASE WHEN @SortBy = 14 AND @SortOrder = 'asc'
THEN MD.Framalink END ASC,
  CASE WHEN @SortBy = 14 AND @SortOrder = 'desc'
THEN MD.Framalink END DESC,
CASE WHEN @SortBy = 15 AND @SortOrder = 'asc'
THEN MD.MachineNumber END ASC,
  CASE WHEN @SortBy = 15 AND @SortOrder = 'desc'
THEN MD.MachineNumber END DESC,
CASE WHEN @SortBy = 16 AND @SortOrder = 'asc'
THEN MD.Other5 END ASC,
  CASE WHEN @SortBy = 16 AND @SortOrder = 'desc'
THEN MD.Other5 END DESC,
CASE WHEN @SortBy = 17 AND @SortOrder = 'asc'
THEN MD.Other6 END ASC,
CASE WHEN @SortBy = 17 AND @SortOrder = 'desc'
THEN MD.Other6 END DESC,
CASE WHEN @SortBy = 18 AND @SortOrder = 'asc'
THEN MD.Other8 END ASC,
CASE WHEN @SortBy = 18 AND @SortOrder = 'desc'
THEN MD.Other8 END DESC,
CASE WHEN @SortBy = 19 AND @SortOrder = 'asc'
THEN MD.Options END ASC,
CASE WHEN @SortBy = 19 AND @SortOrder = 'desc'
THEN MD.Options END DESC,
CASE WHEN @SortBy = 20 AND @SortOrder = 'asc'
THEN MD.InterfaceScale END ASC,
  CASE WHEN @SortBy = 20 AND @SortOrder = 'desc'
THEN MD.InterfaceScale END DESC,
CASE WHEN @SortBy = 21 AND @SortOrder = 'asc'
THEN MD.Other1 END ASC,
  CASE WHEN @SortBy = 21 AND @SortOrder = 'desc'
THEN MD.Other1 END DESC,
CASE WHEN @SortBy = 22 AND @SortOrder = 'asc'
THEN MD.Other2 END ASC,
  CASE WHEN @SortBy = 22 AND @SortOrder = 'desc'
THEN MD.Other2 END DESC,
CASE WHEN @SortBy = 23 AND @SortOrder = 'asc'
THEN MD.Other3 END ASC,
  CASE WHEN @SortBy = 23 AND @SortOrder = 'desc'
THEN MD.Other3 END DESC,
CASE WHEN @SortBy = 24 AND @SortOrder = 'asc'
THEN MD.Other4 END ASC,
  CASE WHEN @SortBy = 24 AND @SortOrder = 'desc'
THEN MD.Other4 END DESC,
CASE WHEN @SortBy = 25 AND @SortOrder = 'asc'
THEN ST.Value END ASC,
  CASE WHEN @SortBy = 25 AND @SortOrder = 'desc'
THEN ST.Value END DESC,
CASE WHEN @SortBy = 26 AND @SortOrder = 'asc'
THEN SST.Value END ASC,
  CASE WHEN @SortBy = 26 AND @SortOrder = 'desc'
THEN SST.Value END DESC,
CASE WHEN @SortBy = 27 AND @SortOrder = 'asc'
THEN MD.MachineConfigID END ASC,
  CASE WHEN @SortBy = 27 AND @SortOrder = 'desc'
THEN MD.MachineConfigID END DESC,
CASE WHEN @SortBy = 28 AND @SortOrder = 'asc'
THEN MD.MachineConfigID END ASC,
  CASE WHEN @SortBy = 28 AND @SortOrder = 'desc'
THEN MD.MachineConfigID END DESC,
CASE WHEN @SortBy = 29 AND @SortOrder = 'asc'
THEN MD.IsLoanUnit END ASC,
  CASE WHEN @SortBy = 29 AND @SortOrder = 'desc'
THEN MD.IsLoanUnit END DESC,
CASE WHEN @SortBy = 30 AND @SortOrder = 'asc'
THEN MD.Installed END ASC,
  CASE WHEN @SortBy = 30 AND @SortOrder = 'desc'
THEN MD.Installed END DESC,
CASE WHEN @SortBy = 31 AND @SortOrder = 'asc'
THEN MD.RMSDate END ASC,
  CASE WHEN @SortBy = 31 AND @SortOrder = 'desc'
THEN MD.RMSDate END DESC,
CASE WHEN @SortBy = 32 AND @SortOrder = 'asc'
THEN MD.Guaranteedate END ASC,
  CASE WHEN @SortBy = 32 AND @SortOrder = 'desc'
THEN MD.Guaranteedate END DESC,
CASE WHEN @SortBy = 33 AND @SortOrder = 'asc'
THEN sm.Firstname + ' ' + sm.Surname END ASC,
  CASE WHEN @SortBy = 33 AND @SortOrder = 'desc'
THEN sm.Firstname + ' ' + sm.Surname END DESC,
CASE WHEN @SortBy = 34 AND @SortOrder = 'asc'
THEN MD.DateReceived END ASC,
  CASE WHEN @SortBy = 34 AND @SortOrder = 'desc'
THEN MD.DateReceived END DESC,
CASE WHEN @SortBy = 35 AND @SortOrder = 'asc'
THEN cu.Firstname + ' ' + cu.Surname END ASC,
  CASE WHEN @SortBy = 35 AND @SortOrder = 'desc'
THEN cu.Firstname + ' ' + cu.Surname END DESC,
CASE WHEN @SortBy = 36 AND @SortOrder = 'asc'
THEN MD.DateCollected END ASC,
  CASE WHEN @SortBy = 36 AND @SortOrder = 'desc'
THEN MD.DateCollected END DESC,
CASE WHEN @SortBy = 37 AND @SortOrder = 'asc'
THEN ws.Firstname + ' ' + ws.Surname END ASC,
  CASE WHEN @SortBy = 37 AND @SortOrder = 'desc'
THEN ws.Firstname + ' ' + ws.Surname END DESC,
CASE WHEN @SortBy = 38 AND @SortOrder = 'asc'
THEN MD.SupplierDateSent END ASC,
  CASE WHEN @SortBy = 38 AND @SortOrder = 'desc'
THEN MD.SupplierDateSent END DESC,
CASE WHEN @SortBy = 39 AND @SortOrder = 'asc'
THEN MD.SupplierDateReceived END ASC,
  CASE WHEN @SortBy = 39 AND @SortOrder = 'desc'
THEN MD.SupplierDateReceived END DESC,
CASE WHEN @SortBy = 40 AND @SortOrder = 'asc'
THEN MD.Scrapped END ASC,
  CASE WHEN @SortBy = 40 AND @SortOrder = 'desc'
THEN MD.Scrapped END DESC,
CASE WHEN @SortBy = 41 AND @SortOrder = 'asc'
THEN E.Company END ASC,
  CASE WHEN @SortBy = 41 AND @SortOrder = 'desc'
THEN E.Company END DESC,
CASE WHEN @SortBy = 42 AND @SortOrder = 'asc'
THEN LL.Value END ASC,
  CASE WHEN @SortBy = 42 AND @SortOrder = 'desc'
THEN LL.Value END DESC,
CASE WHEN @SortBy = 43 AND @SortOrder = 'asc'
THEN jms.Value END ASC,
  CASE WHEN @SortBy = 43 AND @SortOrder = 'desc'
THEN jms.Value END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO