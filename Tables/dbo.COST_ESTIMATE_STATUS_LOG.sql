CREATE TABLE [dbo].[COST_ESTIMATE_STATUS_LOG] (
  [COST_ESTIMATE_STATUS_LOG_ID] [int] IDENTITY,
  [DocID] [bigint] NULL,
  [NewDocStatus] [varchar](50) NULL,
  [OldDocStatus] [varchar](50) NULL,
  [DateChanged] [datetime] NULL,
  [UserID] [int] NULL,
  [DaysInStatus] [int] NULL,
  [OnlineApprover] [int] NULL,
  [IPAddress] [varchar](50) NULL,
  [IsTermsConditionAccepted] [bit] NULL,
  CONSTRAINT [PK_COST_ESTIMATE_STATUS_LOG] PRIMARY KEY CLUSTERED ([COST_ESTIMATE_STATUS_LOG_ID])
)
ON [PRIMARY]
GO