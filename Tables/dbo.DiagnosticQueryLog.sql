CREATE TABLE [dbo].[DiagnosticQueryLog] (
  [ID] [int] IDENTITY,
  [RequestID] [uniqueidentifier] NOT NULL CONSTRAINT [DF_DiagnosticQueryLog_RequestID] DEFAULT ('00000000-0000-0000-0000-000000000000'),
  [SingleCopyParameter] [varchar](max) NOT NULL CONSTRAINT [DF_DiagnosticQueryLog_SingleCopyParameter] DEFAULT (''),
  [QueryID] [int] NOT NULL CONSTRAINT [DF_DiagnosticQueryLog_Query] DEFAULT (-1),
  [RequestQueryID] [int] NOT NULL CONSTRAINT [DF_DiagnosticQueryLog_QueryID] DEFAULT (-1),
  [ExecutionDurationMilliseconds] [float] NOT NULL CONSTRAINT [DF_DiagnosticQueryLog_ExecutionDurationMilliseconds] DEFAULT (0),
	[TimeSinceRequestStart] [float] NOT NULL CONSTRAINT [DF_DiagnosticQueryLog_TimeSinceRequestStart]  DEFAULT (0)
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO