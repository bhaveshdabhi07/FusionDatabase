CREATE TYPE [dbo].[DrivingLicenseType] AS TABLE (
  [DrivingLicenseId] [int] NULL,
  [StaffDetailsId] [int] NULL,
  [LicenseTypeId] [int] NULL,
  [DateOfIssue] [datetime] NULL,
  [PlaceOfIssue] [int] NULL,
  [DrivingPeriod] [int] NULL,
  [LicenseExpiryDate] [datetime] NULL,
  [OperatingLicenseType] [int] NULL,
  [OperatingLicenseExpiryDate] [datetime] NULL
)
GO