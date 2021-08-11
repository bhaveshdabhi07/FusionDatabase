CREATE TABLE [dbo].[EmailLog] (
  [EmailLogID] [int] IDENTITY NOT FOR REPLICATION,
  [EmailSubject] [varchar](8000) NULL,
  [EmailRcptID] [int] NULL,
  [EmailTime] [datetime] NULL,
  [EmailAddr] [varchar](300) NULL,
  [EmailStatus] [varchar](50) NULL,
  [SendByID] [int] NULL,
  [Response] [bit] NULL,
  [StaffID] [bigint] NULL,
  CONSTRAINT [PK_EmailLog] PRIMARY KEY CLUSTERED ([EmailLogID])
)
ON [PRIMARY]
GO