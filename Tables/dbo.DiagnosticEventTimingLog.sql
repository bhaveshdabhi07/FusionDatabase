CREATE TABLE [dbo].[DiagnosticEventTimingLog] (
  [ID] [int] IDENTITY,
  [RequestID] [uniqueidentifier] NOT NULL CONSTRAINT [DF_DiagnosticEventTimingLog_RequestID] DEFAULT ('00000000-0000-0000-0000-000000000000'),
  [EventID] [int] NOT NULL CONSTRAINT [DF_DiagnosticEventTimingLog_EventID] DEFAULT (-1),
  [MillisecondValue] [float] NOT NULL DEFAULT (0)
)
ON [PRIMARY]
GO