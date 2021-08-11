CREATE TABLE [dbo].[DrivingLicense] (
  [DrivingLicenseId] [int] IDENTITY,
  [StaffDetailsId] [int] NULL,
  [LicenseTypeId] [int] NULL,
  [DateOfIssue] [datetime] NULL,
  [PlaceOfIssue] [int] NULL,
  [DrivingPeriod] [int] NULL,
  [LicenseExpiryDate] [datetime] NULL,
  [OperatingLicenseType] [int] NULL,
  [OperatingLicenseExpiryDate] [datetime] NULL,
  [Document] [nvarchar](max) NULL,
  [FileName] [nvarchar](max) NULL,
  CONSTRAINT [PK_DrivingLicense] PRIMARY KEY CLUSTERED ([DrivingLicenseId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO