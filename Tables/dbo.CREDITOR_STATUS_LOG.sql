CREATE TABLE [dbo].[CREDITOR_STATUS_LOG] (
  [CREDITOR_STATUS_LOG_ID] [int] IDENTITY,
  [DocID] [bigint] NULL,
  [NewDocStatus] [varchar](500) NULL,
  [OldDocStatus] [varchar](500) NULL,
  [DateChanged] [datetime] NULL,
  [UserID] [int] NULL,
  [DaysInStatus] [int] NULL,
  [OnlineApprover] [int] NULL,
  [IPAddress] [varchar](5000) NULL,
  CONSTRAINT [PK_CREDITOR_STATUS_LOG] PRIMARY KEY CLUSTERED ([CREDITOR_STATUS_LOG_ID])
)
ON [PRIMARY]
GO