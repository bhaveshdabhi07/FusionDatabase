CREATE TABLE [dbo].[PerformanceMgmtOverall] (
  [ID] [int] IDENTITY,
  [Rating] [int] NULL,
  [UserId] [int] NULL,
  [Potential] [int] NULL,
  [CreateDate] [datetime] NOT NULL,
  [ContractID] [int] NULL,
  CONSTRAINT [PK_PerformanceMgmtOverall] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtOverall]
  ADD CONSTRAINT [FK_PerformanceMgmtOverall_Users] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserID]) ON DELETE CASCADE ON UPDATE CASCADE
GO

EXEC sys.sp_addextendedproperty N'MS_Description', N'Not Yet Full - 1, 
Full - 2, 
Exceptional - 3
', 'SCHEMA', N'dbo', 'TABLE', N'PerformanceMgmtOverall', 'COLUMN', N'Rating'
GO

EXEC sys.sp_addextendedproperty N'MS_Description', N'Mystery - 1, 
Growth - 2, 
Tum - 3', 'SCHEMA', N'dbo', 'TABLE', N'PerformanceMgmtOverall', 'COLUMN', N'Potential'
GO