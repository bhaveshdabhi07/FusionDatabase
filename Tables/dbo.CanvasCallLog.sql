CREATE TABLE [dbo].[CanvasCallLog] (
  [CallLogID] [int] IDENTITY NOT FOR REPLICATION,
  [CallCreatorID] [int] NULL,
  [CallDate] [datetime] NULL,
  [Contact] [varchar](100) NULL,
  [DivID] [int] NULL,
  [UserID] [int] NULL,
  [CallDescription] [varchar](500) NULL,
  [Notes] [varchar](1000) NULL,
  [ApptDate] [datetime] NULL,
  [AppiontmentID] [int] NULL,
  [ActionID] [int] NULL,
  [ContactMethodID] [int] NULL,
  [CallOriginID] [int] NULL,
  [CallTypeID] [int] NULL,
  [CallSubject] [varchar](50) NULL,
  [BusResID] [int] NULL,
  [AdvCall] [bit] NULL,
  [CallDirection] [varchar](50) NULL,
  [CreateByID] [int] NULL,
  [isComplete] [bit] NULL,
  [RecurringActionID] [int] NULL,
  [CanvasID] [int] NULL,
  [LeadID] [int] NULL,
  [Company] [varchar](500) NULL
)
ON [PRIMARY]
GO