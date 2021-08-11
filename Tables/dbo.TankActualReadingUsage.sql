CREATE TABLE [dbo].[TankActualReadingUsage] (
  [TankActualReadingUsageID] [int] IDENTITY,
  [TankID] [int] NULL,
  [SiteID] [int] NULL,
  [ActualReading] [decimal](16, 2) NULL,
  [Usage] [decimal](16, 2) NULL,
  [UpdatedDate] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_TankActualReadingUsage] PRIMARY KEY CLUSTERED ([TankActualReadingUsageID])
)
ON [PRIMARY]
GO