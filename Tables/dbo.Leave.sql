CREATE TABLE [dbo].[Leave] (
  [LeaveID] [int] IDENTITY NOT FOR REPLICATION,
  [UserID] [int] NOT NULL,
  [LeaveTypeID] [int] NULL,
  [PeriodTypeID] [int] NULL,
  [DivID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [NoDaysTaken] [float] NULL,
  [LeaveCycle] [nvarchar](255) NULL,
  [Comments] [nvarchar](max) NULL,
  [isGranted] [bit] NULL,
  [JobPositionID] [int] NULL,
  [TimeSheet] [int] NULL,
  [LeaveProfileID] [int] NULL,
  [Appr1] [int] NULL,
  [Appr2] [int] NULL,
  [Appr3] [int] NULL,
  [isAppr1] [bit] NULL,
  [isAppr2] [bit] NULL,
  [isAppr3] [bit] NULL,
  [SickNoteFileName] [varchar](500) NULL,
  [IsRequested] [bit] NULL,
  [IsRejected] [bit] NULL,
  [DateCreated] [datetime] NULL,
  [DateApproved] [datetime] NULL,
  [ApproveComments] [nvarchar](255) NULL,
  [StudyNoteFileName] [varchar](500) NULL,
  [NoticeSent] [bit] NULL,
  [LeaveApplied] [bit] NULL,
  [IsBatched] [bit] NULL,
  [SMSReminder] [bit] NULL,
  [HoursPerDay] [int] NOT NULL CONSTRAINT [DF_Leave_HoursPerDay] DEFAULT (8),
  CONSTRAINT [PK_Leave] PRIMARY KEY CLUSTERED ([LeaveID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_Leave_DivID]
  ON [dbo].[Leave] ([DivID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Leave_LeaveTypeID]
  ON [dbo].[Leave] ([LeaveTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Leave_PeriodTypeID]
  ON [dbo].[Leave] ([PeriodTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Leave_UserID]
  ON [dbo].[Leave] ([UserID])
  ON [PRIMARY]
GO