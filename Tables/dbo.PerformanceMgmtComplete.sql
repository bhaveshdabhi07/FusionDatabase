CREATE TABLE [dbo].[PerformanceMgmtComplete] (
  [ID] [int] IDENTITY,
  [UserId] [int] NOT NULL,
  [Year] [int] NOT NULL,
  [CreateDate] [datetime] NOT NULL,
  [Section] [int] NOT NULL,
  [LinkId] [uniqueidentifier] NULL,
  [Action] [varchar](1) NULL CONSTRAINT [DF_PerformanceMgmtComplete_Action] DEFAULT ('P'),
  [ActionUserId] [int] NULL,
  [ActionDate] [datetime] NULL,
  [DeclineComments] [varchar](max) NULL,
  [IsLinkExpired] [bit] NULL,
  [TempID] [int] NULL,
  [ContractType] [int] NULL,
  [OverallPath] [varchar](5000) NULL,
  [PotentialPath] [varchar](5000) NULL,
  CONSTRAINT [PK_PerformanceMgmtComplete] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtComplete]
  ADD CONSTRAINT [FK_PerformanceMgmtComplete_Users] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserID])
GO

EXEC sys.sp_addextendedproperty N'MS_Description', N'1 - Contract, 
2 - Interim, 
3 - Final', 'SCHEMA', N'dbo', 'TABLE', N'PerformanceMgmtComplete', 'COLUMN', N'Section'
GO

EXEC sys.sp_addextendedproperty N'MS_Description', N'P - Pending,S-Submitted,
A - Accepted,
R - Rejected
', 'SCHEMA', N'dbo', 'TABLE', N'PerformanceMgmtComplete', 'COLUMN', N'Action'
GO