CREATE TABLE [dbo].[DiagnosticQueryParameterLog](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[QueryID] [int] NOT NULL CONSTRAINT [DF_DiagnosticQueryParameterLog_QueryID] DEFAULT (-1),
	[ParameterName] [varchar](50) NOT NULL CONSTRAINT [DF_DiagnosticQueryParameterLog_ParameterName] DEFAULT (''),
	[SqlValue] [varchar](max) NULL,
	[SqlDbType] [tinyint] NOT NULL CONSTRAINT [DF_DiagnosticQueryParameterLog_SqlDbType] DEFAULT (255),
	[Size] [int] NOT NULL CONSTRAINT [DF_DiagnosticQueryParameterLog_Size] DEFAULT (0),
 CONSTRAINT [PK_DiagnosticQueryParameterLog] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[DiagnosticQueryParameterLog]  WITH CHECK ADD  CONSTRAINT [FK_DiagnosticQueryParameterLog_DiagnosticQueryLog] FOREIGN KEY([QueryID])
REFERENCES [dbo].[DiagnosticQueryLog] ([ID])
GO

ALTER TABLE [dbo].[DiagnosticQueryParameterLog] CHECK CONSTRAINT [FK_DiagnosticQueryParameterLog_DiagnosticQueryLog]
GO