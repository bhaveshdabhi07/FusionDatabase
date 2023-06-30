CREATE TABLE [dbo].[DiagnosticQueryParameterLog] (
  [ID] [int] IDENTITY,
  [RequestID] [uniqueidentifier] NOT NULL CONSTRAINT [DF_DiagnosticQueryParameterLog_RequestID] DEFAULT ('00000000-0000-0000-0000-000000000000'),
  [RequestQueryID] [int] NOT NULL CONSTRAINT [DF_DiagnosticQueryParameterLog_QueryID] DEFAULT (-1),
  [ParameterName] [varchar](50) NOT NULL CONSTRAINT [DF_DiagnosticQueryParameterLog_ParameterName] DEFAULT (''),
  [SqlValue] [varchar](max) NULL,
  [SqlDbType] [tinyint] NOT NULL CONSTRAINT [DF_DiagnosticQueryParameterLog_SqlDbType] DEFAULT (255),
  [Size] [int] NOT NULL CONSTRAINT [DF_DiagnosticQueryParameterLog_Size] DEFAULT (0)
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO