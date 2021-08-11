CREATE TABLE [dbo].[Dynamics_MeterEntries] (
  [ID] [int] IDENTITY,
  [Company] [varchar](500) NULL,
  [Description] [varchar](500) NULL,
  [ActiveContractNo] [varchar](500) NULL,
  [SerialNo] [varchar](500) NULL,
  [CustomerNo] [varchar](500) NULL,
  [MeterCode] [varchar](500) NULL,
  [MthAvg] [varchar](500) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO