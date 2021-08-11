CREATE TABLE [dbo].[PerformanceContractStatus_Log] (
  [StatusLogID] [int] IDENTITY,
  [ContractID] [int] NULL,
  [OldStatus] [varchar](100) NULL,
  [Status] [varchar](100) NULL,
  [UserID] [int] NULL,
  [ModifierType] [int] NULL,
  [Date] [datetime] NULL,
  CONSTRAINT [PK_PerformanceContractStatus_Log] PRIMARY KEY CLUSTERED ([StatusLogID])
)
ON [PRIMARY]
GO