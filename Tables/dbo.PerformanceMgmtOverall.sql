CREATE TABLE [dbo].[PerformanceMgmtOverall] (
  [ID] [int] IDENTITY,
  [Rating] [int] NULL,
  [UserId] [int] NULL,
  [Potential] [int] NULL,
  [CreateDate] [datetime] NOT NULL,
  [ContractID] [int] NULL,
  [OverallFinalAverage] [decimal](18, 2) NULL,
  [RatingAverage] [decimal](18, 2) NULL,
  [AgreedFinalRating] [decimal](18, 2) NULL,
  [OverallComments] [varchar](800) NULL,
  CONSTRAINT [PK_PerformanceMgmtOverall] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtOverall]
  ADD CONSTRAINT [FK_PerformanceMgmtOverall_Users] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserID]) ON DELETE CASCADE ON UPDATE CASCADE
GO

DECLARE @value SQL_VARIANT = CAST(N'Not Yet Full - 1, 
Full - 2, 
Exceptional - 3
' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(49))
EXEC sys.sp_addextendedproperty N'MS_Description', @value, 'SCHEMA', N'dbo', 'TABLE', N'PerformanceMgmtOverall', 'COLUMN', N'Rating'
GO

DECLARE @value SQL_VARIANT = CAST(N'Mystery - 1, 
Growth - 2, 
Tum - 3' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(36))
EXEC sys.sp_addextendedproperty N'MS_Description', @value, 'SCHEMA', N'dbo', 'TABLE', N'PerformanceMgmtOverall', 'COLUMN', N'Potential'
GO

DECLARE @value SQL_VARIANT = CAST(N'Not Yet Full - 1, 
Full - 2, 
Exceptional - 3
' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(49))


DECLARE @value SQL_VARIANT = CAST(N'Mystery - 1, 
Growth - 2, 
Tum - 3' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(36))