CREATE TABLE [dbo].[DiagnosticQueryLog](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[RequestId] [int] NOT NULL,
	[SingleCopyParameter] [varchar](max) NOT NULL CONSTRAINT [DF_DiagnosticQueryLog_SingleCopyParameter] DEFAULT (''),
	[QueryCacheID] [int] NOT NULL,
	[ExecutionDurationMilliseconds] [float] NOT NULL CONSTRAINT [DF_DiagnosticQueryLog_ExecutionDurationMilliseconds] DEFAULT (0),
	[TimeSinceRequestStart] [float] NOT NULL  CONSTRAINT [DF_DiagnosticQueryLog_TimeSinceRequestStart]  DEFAULT (0),
 CONSTRAINT [PK_DiagnosticQueryLog] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[DiagnosticQueryLog]  WITH CHECK ADD  CONSTRAINT [FK_DiagnosticQueryLog_DiagnosticQueryCache] FOREIGN KEY([QueryCacheID])
REFERENCES [dbo].[DiagnosticQueryCache] ([ID])
GO

ALTER TABLE [dbo].[DiagnosticQueryLog] CHECK CONSTRAINT [FK_DiagnosticQueryLog_DiagnosticQueryCache]
GO

ALTER TABLE [dbo].[DiagnosticQueryLog]  WITH CHECK ADD  CONSTRAINT [FK_DiagnosticQueryLog_DiagnosticRequestLog] FOREIGN KEY([RequestId])
REFERENCES [dbo].[DiagnosticRequestLog] ([ID])
GO

ALTER TABLE [dbo].[DiagnosticQueryLog] CHECK CONSTRAINT [FK_DiagnosticQueryLog_DiagnosticRequestLog]
GO

CREATE NONCLUSTERED INDEX [IX_DiagnosticQueryLog_RequestId] ON [dbo].[DiagnosticQueryLog]
(
	[RequestId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_DiagnosticQueryLog_QueryCacheId] ON [dbo].[DiagnosticQueryLog]
(
	[QueryCacheID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
