CREATE TABLE [dbo].[NHCRateUpdateLog] (
  [NHCRateLogID] [int] IDENTITY,
  [NHCRateID] [int] NULL,
  [OldValue] [float] NULL,
  [NewValue] [float] NULL,
  [Perc] [float] NULL,
  [DateChanged] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_NHCRateUpdateLog] PRIMARY KEY CLUSTERED ([NHCRateLogID])
)
ON [PRIMARY]
GO