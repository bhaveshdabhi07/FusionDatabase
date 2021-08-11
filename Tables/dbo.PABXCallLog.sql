CREATE TABLE [dbo].[PABXCallLog] (
  [CallLogID] [int] IDENTITY,
  [Extension] [varchar](20) NULL,
  [StartTime] [datetime] NULL,
  [DurationSecs] [int] NULL,
  [DTMF] [varchar](50) NULL,
  [IsIncoming] [bit] NULL,
  [Raw] [varchar](200) NULL,
  PRIMARY KEY CLUSTERED ([CallLogID])
)
ON [PRIMARY]
GO