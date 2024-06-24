CREATE TABLE [dbo].[PerformanceMgmtComplete] (
  [ID] [int] IDENTITY,
  [UserId] [int] NOT NULL,
  [Year] [int] NOT NULL,
  [CreateDate] [datetime] NOT NULL,
  [Section] [int] NOT NULL,
  [LinkId] [uniqueidentifier] NULL,
  [Action] [varchar](2) NULL,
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
  [DateModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  CONSTRAINT [PK_PerformanceMgmtComplete] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtComplete]
  ADD CONSTRAINT [FK_PerformanceMgmtComplete_Users] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserID])
GO