CREATE TABLE [dbo].[AssetReg_report] (
  [AssetMailID] [int] IDENTITY,
  [DateCreated] [datetime] NOT NULL CONSTRAINT [DF_AssetReg_report_DateCreated] DEFAULT (getdate()),
  [IsSent] [bit] NULL,
  [DateSent] [datetime] NULL,
  [WeekDay] [varchar](50) NULL,
  CONSTRAINT [PK_AssetReg_report] PRIMARY KEY CLUSTERED ([AssetMailID])
)
ON [PRIMARY]
GO