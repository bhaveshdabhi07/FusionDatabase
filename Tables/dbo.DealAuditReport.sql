CREATE TABLE [dbo].[DealAuditReport] (
  [DealAuditID] [int] IDENTITY,
  [UserID] [int] NULL,
  [DealID] [int] NULL,
  [Date] [datetime] NULL
)
ON [PRIMARY]
GO