CREATE TABLE [dbo].[AsteriskCalls] (
  [AsteriskCallID] [int] IDENTITY,
  [Processed] [bit] NULL,
  [CallDate] [datetime] NULL,
  [ClID] [varchar](80) NULL,
  [Channel] [varchar](80) NULL,
  [Src] [varchar](80) NULL,
  [Dst] [varchar](80) NULL,
  [Context] [varchar](80) NULL,
  [Duration] [int] NULL,
  [Disposition] [varchar](45) NULL
)
ON [PRIMARY]
GO