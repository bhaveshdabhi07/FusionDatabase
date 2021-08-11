CREATE TABLE [dbo].[LicenseRegistry] (
  [LicenseRegistryID] [int] IDENTITY,
  [LicenseID] [int] NULL,
  [LicenseDate] [datetime] NULL,
  [NoOfLicenses] [int] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  CONSTRAINT [PK_LicenseRegistry] PRIMARY KEY CLUSTERED ([LicenseRegistryID])
)
ON [PRIMARY]
GO