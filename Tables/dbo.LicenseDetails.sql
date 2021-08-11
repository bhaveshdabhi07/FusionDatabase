CREATE TABLE [dbo].[LicenseDetails] (
  [LicenseID] [int] IDENTITY,
  [LicenseNum] [varchar](50) NULL,
  [TestDate] [datetime] NULL,
  [ExpiryDate] [datetime] NULL,
  [NumPersons] [varchar](50) NULL,
  [EngineNum] [varchar](50) NULL,
  [Notes] [varchar](50) NULL,
  [FleetID] [int] NULL,
  [TypeID] [int] NULL
)
ON [PRIMARY]
GO