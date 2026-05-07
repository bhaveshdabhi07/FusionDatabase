CREATE TABLE [dbo].[RosterConfig] (
  [ID] [int] IDENTITY,
  [RosterPattern] [varchar](200) NULL,
  [PatternPeriodID] [int] NULL,
  [ShiftTypeID] [int] NULL,
  [IsActive] [bit] NOT NULL CONSTRAINT [DF_RosterConfig_IsActive] DEFAULT (1),
  [Comments] [varchar](2000) NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  CONSTRAINT [PK_RosterConfig] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[RosterConfig]
  ADD CONSTRAINT [FK_RosterConfig_Lookup_PatternPeriod] FOREIGN KEY ([PatternPeriodID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[RosterConfig]
  ADD CONSTRAINT [FK_RosterConfig_Lookup_ShiftType] FOREIGN KEY ([ShiftTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[RosterConfig]
  ADD CONSTRAINT [FK_RosterConfig_Users_CreatedBy] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[RosterConfig]
  ADD CONSTRAINT [FK_RosterConfig_Users_ModifiedBy] FOREIGN KEY ([ModifiedBy]) REFERENCES [dbo].[Users] ([UserID])
GO