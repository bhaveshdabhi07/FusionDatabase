CREATE TABLE [dbo].[PerformanceMgmtOverallDetails] (
  [ID] [int] IDENTITY,
  [OverallId] [int] NOT NULL,
  [NavId] [int] NOT NULL,
  [CreateDate] [datetime] NOT NULL,
  [LookupID] [int] NULL,
  [LookUpIDs] [varchar](max) NULL,
  CONSTRAINT [PK_PerformanceMgmtOverallDetails] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtOverallDetails]
  ADD CONSTRAINT [FK_PerformanceMgmtOverallDetails_PerformanceMgmtContractNav1] FOREIGN KEY ([NavId]) REFERENCES [dbo].[PerformanceMgmtContractNav] ([ID]) ON DELETE CASCADE ON UPDATE CASCADE
GO

ALTER TABLE [dbo].[PerformanceMgmtOverallDetails]
  ADD CONSTRAINT [FK_PerformanceMgmtOverallDetails_PerformanceMgmtOverall1] FOREIGN KEY ([OverallId]) REFERENCES [dbo].[PerformanceMgmtOverall] ([ID]) ON DELETE CASCADE ON UPDATE CASCADE
GO