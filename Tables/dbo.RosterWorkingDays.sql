CREATE TABLE [dbo].[RosterWorkingDays] (
  [ID] [int] IDENTITY,
  [RosterConfigID] [int] NOT NULL,
  [Day] [varchar](50) NULL,
  [IsWorking] [bit] NOT NULL CONSTRAINT [DF_RosterWorkingDays_IsWorking] DEFAULT (0),
  [StartTime] [time] NULL,
  [EndTime] [time] NULL,
  CONSTRAINT [PK_RosterWorkingDays] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[RosterWorkingDays]
  ADD CONSTRAINT [FK_RosterWorkingDays_RosterConfig] FOREIGN KEY ([RosterConfigID]) REFERENCES [dbo].[RosterConfig] ([ID])
GO