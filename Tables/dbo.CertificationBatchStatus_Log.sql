CREATE TABLE [dbo].[CertificationBatchStatus_Log] (
  [ID] [int] IDENTITY,
  [entityID] [int] NULL,
  [StatusID] [int] NULL,
  [BatchID] [int] NULL,
  [Status] [varchar](100) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  [CurrentStatus] [varchar](100) NULL,
  [DaysInStatus] [int] NULL,
  CONSTRAINT [PK_CertificationBatchStatus_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO