CREATE TABLE [dbo].[DEBTOR_STATUS_LOG] (
  [DEBTOR_STATUS_LOG_ID] [int] IDENTITY,
  [DocID] [bigint] NULL,
  [NewDocStatus] [varchar](500) NULL,
  [OldDocStatus] [varchar](500) NULL,
  [DateChanged] [datetime] NULL,
  [UserID] [int] NULL,
  [DaysInStatus] [int] NULL,
  [OnlineApprover] [int] NULL,
  [IPAddress] [varchar](5000) NULL,
  CONSTRAINT [PK_DEBTOR_STATUS_LOG] PRIMARY KEY CLUSTERED ([DEBTOR_STATUS_LOG_ID])
)
ON [PRIMARY]
GO