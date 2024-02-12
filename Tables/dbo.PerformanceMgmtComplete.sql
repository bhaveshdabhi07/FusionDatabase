CREATE TABLE [dbo].[PerformanceMgmtComplete] (
  [ID] [int] IDENTITY,
  [UserId] [int] NOT NULL,
  [Year] [int] NOT NULL,
  [CreateDate] [datetime] NOT NULL,
  [Section] [int] NOT NULL,
  [LinkId] [uniqueidentifier] NULL,
  [Action] [varchar](2) NULL CONSTRAINT [DF_PerformanceMgmtComplete_Action] DEFAULT ('P'),
  [ActionUserId] [int] NULL,
  [ActionDate] [datetime] NULL,
  [DeclineComments] [varchar](max) NULL,
  [IsLinkExpired] [bit] NULL,
  [TempID] [int] NULL,
  [ContractType] [int] NULL,
  [OverallPath] [varchar](5000) NULL,
  [PotentialPath] [varchar](5000) NULL,
  [EmployeeReviewer1] [int] NULL,
  [EmployeeReviewer2] [int] NULL,
  [ManagerReviewer1] [int] NULL,
  [ManagerReviewer2] [int] NULL,
  CONSTRAINT [PK_PerformanceMgmtComplete] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtComplete]
  ADD CONSTRAINT [FK_PerformanceMgmtComplete_Users] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserID])
GO

DECLARE @value SQL_VARIANT = CAST(N'1 - Contract, 
2 - Interim, 
3 - Final' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(40))
EXEC sys.sp_addextendedproperty N'MS_Description', @value, 'SCHEMA', N'dbo', 'TABLE', N'PerformanceMgmtComplete', 'COLUMN', N'Section'
GO

DECLARE @value SQL_VARIANT = CAST(N'P - Pending,S-Submitted,
A - Accepted,
R - Rejected
' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(55))
EXEC sys.sp_addextendedproperty N'MS_Description', @value, 'SCHEMA', N'dbo', 'TABLE', N'PerformanceMgmtComplete', 'COLUMN', N'Action'
GO