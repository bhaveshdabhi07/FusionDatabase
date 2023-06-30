CREATE TABLE [dbo].[DiagnosticRequestLog] (
  [ID] [int] IDENTITY,
  [RequestID] [uniqueidentifier] NOT NULL CONSTRAINT [DF_DiagnosticRequestLog_RequestID] DEFAULT ('00000000-0000-0000-0000-000000000000'),
  [DateStart] [datetime2] NOT NULL CONSTRAINT [DF_DiagnosticRequestLog_DateStart] DEFAULT ('19700101'),
  [DateEnd] [datetime2] NOT NULL CONSTRAINT [DF_DiagnosticRequestLog_DateEnd] DEFAULT ('19700101'),
  [ControllerName] [varchar](50) NOT NULL CONSTRAINT [DF_DiagnosticRequestLog_ControllerName] DEFAULT (''),
  [ActionName] [varchar](50) NOT NULL CONSTRAINT [DF_DiagnosticRequestLog_ActionName] DEFAULT (''),
  [MillisecondsSinceApplicationStart] [float] NOT NULL DEFAULT (0)
)
ON [PRIMARY]
GO