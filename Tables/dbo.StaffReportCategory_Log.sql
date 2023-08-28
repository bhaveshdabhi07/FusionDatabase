CREATE TABLE [dbo].[StaffReportCategory_Log] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ChangedToReportCategoryID] [int] NULL,
  [CurrentReportCategoryID] [int] NULL,
  [UserID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [DateChanged] [datetime] NULL,
  [DPTIsUpdated] [bit] NULL,
  [ChangedFromReportCategoryID] [int] NULL,
  [ReportCategory] [varchar](500) NULL,
  [CurrentReportCategory] [varchar](500) NULL,
  [ChangeReason] [varchar](250) NULL,
  CONSTRAINT [PK_StaffReportCategory_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO