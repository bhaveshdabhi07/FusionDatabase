CREATE TABLE [dbo].[DocumentFlow] (
  [DocumentFlowID] [int] IDENTITY,
  [TriggerDocument] [varchar](255) NULL,
  [TriggerStatus] [varchar](50) NULL,
  [NewDocument] [varchar](50) NULL,
  [ForEach] [varchar](50) NULL,
  [NamedFrom] [varchar](50) NULL,
  [AddToExisting] [bit] NULL,
  [FutureDated] [float] NULL,
  [DivisionID] [int] NULL,
  [Duplicate] [bit] NULL,
  [IsInActive] [bit] NULL,
  CONSTRAINT [PK_DocumentFlow] PRIMARY KEY CLUSTERED ([DocumentFlowID])
)
ON [PRIMARY]
GO