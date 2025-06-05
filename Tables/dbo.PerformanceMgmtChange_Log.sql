CREATE TABLE [dbo].[PerformanceMgmtChange_Log] (
  [LogID] [int] IDENTITY,
  [Type] [varchar](100) NULL,
  [UserID] [int] NULL,
  [OldValue] [varchar](500) NULL,
  [NewValue] [varchar](500) NULL,
  [UpdatedBy] [int] NULL,
  [DateUpdated] [datetime] NULL,
  CONSTRAINT [PK_PerformanceMgmtChange_Log] PRIMARY KEY CLUSTERED ([LogID])
)
ON [PRIMARY]
GO