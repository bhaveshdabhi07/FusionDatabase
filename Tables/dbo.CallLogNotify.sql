CREATE TABLE [dbo].[CallLogNotify] (
  [CallLogNotifyID] [int] IDENTITY,
  [CallLogID] [int] NULL,
  [NotifyID] [int] NULL,
  CONSTRAINT [PK_CallLogNotify] PRIMARY KEY CLUSTERED ([CallLogNotifyID])
)
ON [PRIMARY]
GO