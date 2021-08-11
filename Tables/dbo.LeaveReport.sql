CREATE TABLE [dbo].[LeaveReport] (
  [LeaveReportMailID] [int] IDENTITY,
  [DateCreated] [datetime] NULL CONSTRAINT [DF_LeaveReport_DateCreated] DEFAULT (getdate()),
  [Apporval] [int] NULL,
  [isApprovalSent] [bit] NULL,
  [Appdate] [datetime] NULL,
  [ispending] [bit] NULL,
  [PendingDate] [datetime] NULL,
  [WeekDays] [varchar](50) NULL,
  [WeekDate] [varchar](50) NULL,
  [isDeclined] [bit] NULL,
  [DeclinedDate] [datetime] NULL,
  [IsExec] [bit] NULL,
  CONSTRAINT [PK__LeaveRep__8CEE101633965524] PRIMARY KEY CLUSTERED ([LeaveReportMailID])
)
ON [PRIMARY]
GO