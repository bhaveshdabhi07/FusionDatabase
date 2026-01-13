CREATE TABLE [dbo].[DiagnosticEventTimingLog](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[RequestId] [int] NOT NULL,
	[EventID] [int] NOT NULL CONSTRAINT [DF_DiagnosticEventTimingLog_EventID] DEFAULT (-1),
	[MillisecondValue] [float] NOT NULL DEFAULT (0),
 CONSTRAINT [PK_DiagnosticEventTimingLog] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[DiagnosticEventTimingLog]  WITH CHECK ADD  CONSTRAINT [FK_DiagnosticEventTimingLog_DiagnosticRequestLog] FOREIGN KEY([RequestId])
REFERENCES [dbo].[DiagnosticRequestLog] ([ID])
GO

ALTER TABLE [dbo].[DiagnosticEventTimingLog] CHECK CONSTRAINT [FK_DiagnosticEventTimingLog_DiagnosticRequestLog]
GO

CREATE NONCLUSTERED INDEX [IX_DiagnosticEventTimingLog_RequestId] ON [dbo].[DiagnosticEventTimingLog]
(
	[RequestId] ASC,
	[EventID] ASC
)
INCLUDE([MillisecondValue]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
