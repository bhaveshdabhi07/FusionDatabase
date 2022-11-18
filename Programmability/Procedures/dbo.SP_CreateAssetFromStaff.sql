SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_CreateAssetFromStaff]
AS
----------------------------------------
--Created By : Johan with Freddy Schlechter on his shoulders
--Created Date : 2022-11-16
----------------------------------------

DECLARE @StaffAsset as TABLE
(
StockID int
)

Insert Into @StaffAsset (StockID)
Select
(Select StockId From AccStock where StockCode = 'StaffAsset')



Insert Into AccStock (StockCode,StockDescription,IsTangible,PurchasedBy,SoldBy,SoldByToPurchasedByRatio,JournalID)
Select
'StaffAsset',
'StaffAsset',
0,
(Select Top 1 LookupID From Lookup where Class = 'BuySellUnits'),
(Select Top 1 LookupID From Lookup where Class = 'BuySellUnits'),
1,
-4
From @StaffAsset
Where StockID IS NULL

Insert Into AccASSET (StockId,SerialNo,Notes,DivisionID,CompanyBarcode,StatusID,DateAquired,DateCreated,ActualDateAcquired)
Select
(Select Top 1 StockID From AccStock Where StockCode = 'StaffAsset'),
ISNULL(S.StaffNum,'') + ' - ' + ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,''),
S.StafFID,
S.DepartmentID,
S.StaffNum,
(Select Top 1 LookupId From Lookup where Class LIKE '%Asset%' ANd Value LIKE '%New%'),
S.DateEmployed,
S.DateEmployed,
S.DateEmployed
From Staff S
Left Join StaffAsset PA
ON S.StaffID = PA.StaffID
Left Join AccASSET A
ON PA.AssetID = A.AssetID
Where ISNULL(A.AssetID,0) = 0 --AND S.isActive = 1


Insert Into StaffAsset (StaffID,AssetID,StartDate,EndDate,DivID)
Select
S.StaffID,
A.AssetID,
S.DateEmployed,
DATEADD(year,5,S.DateEmployed),
S.Departmentid
From Staff S
Left Join AccASSET A
ON ISNULL(S.StaffNum,'') + ' - ' + ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') = A.SerialNo AND S.StaffNum = A.CompanyBarcode OR CONVERT(varchar,S.StaffID) = A.Notes
Left Join StaffAsset SA
ON S.staffID = SA.StaffID ANd A.AssetID = SA.AssetID
Where SA.StaffAssetID IS NULL


--Update A
--Set IsDisposed = 1,
--DisposalDate = GetDate()
--From AccASSET A
--Left Join StaffAsset SA
--ON A.AssetID = SA.AssetID
--Left Join Staff S
--ON SA.StaffID = S.StaffID
--Where S.isActive = 0

Update A
Set SerialNo = ISNULL(S.StaffNum,'') + ' - ' + ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,''),
CompanyBarcode = S.StaffNum,
Notes = S.StafFID
From AccASSET A
Left Join StaffAsset SA
ON A.AssetID = SA.AssetID
Left Join Staff S
ON SA.StaffID = S.StaffID
GO