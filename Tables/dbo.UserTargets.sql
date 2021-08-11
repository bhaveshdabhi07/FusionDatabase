CREATE TABLE [dbo].[UserTargets] (
  [UserTargetID] [int] IDENTITY,
  [UserID] [int] NULL,
  [Activity] [varchar](50) NULL,
  [Quantity] [float] NULL,
  [Weight] [float] NULL,
  [PeriodType] [varchar](50) NULL,
  [ApptType] [varchar](50) NULL,
  CONSTRAINT [PK_UserTargets] PRIMARY KEY CLUSTERED ([UserTargetID])
)
ON [PRIMARY]
GO