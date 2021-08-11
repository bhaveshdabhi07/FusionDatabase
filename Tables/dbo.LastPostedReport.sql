CREATE TABLE [dbo].[LastPostedReport] (
  [LeaveReportMailID] [int] IDENTITY,
  [DateCreated] [datetime] NULL,
  [ispending] [bit] NULL,
  [PendingDate] [datetime] NULL,
  [WeekDays] [varchar](50) NULL,
  [WeekDate] [varchar](50) NULL,
  [Approval] [bigint] NULL,
  [IsExec] [bigint] NULL
)
ON [PRIMARY]
GO