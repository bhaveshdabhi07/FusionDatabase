CREATE TABLE [dbo].[TimesheetLimits] (
  [TimesheetLimitID] [int] IDENTITY,
  [Limit] [float] NOT NULL,
  [EmailTemplate] [varchar](8000) NULL,
  [EmailProjectManager] [bit] NULL,
  CONSTRAINT [PK_TimesheetLimits] PRIMARY KEY CLUSTERED ([TimesheetLimitID])
)
ON [PRIMARY]
GO