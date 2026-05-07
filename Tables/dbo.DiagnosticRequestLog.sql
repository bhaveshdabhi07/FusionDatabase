CREATE TABLE [dbo].[DiagnosticRequestLog](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[RequestUUID] [uniqueidentifier] NOT NULL,
	[DateStart] [datetime2](7) NOT NULL CONSTRAINT [DF_DiagnosticRequestLog_DateStart] DEFAULT ('19700101'),
	[DateEnd] [datetime2](7) NOT NULL CONSTRAINT [DF_DiagnosticRequestLog_DateEnd] DEFAULT ('19700101'),
	[ControllerName] [varchar](50) NOT NULL CONSTRAINT [DF_DiagnosticRequestLog_ControllerName] DEFAULT (''),
	[ActionName] [varchar](50) NOT NULL CONSTRAINT [DF_DiagnosticRequestLog_ActionName] DEFAULT (''),
	[MillisecondsSinceApplicationStart] [float] NOT NULL DEFAULT (0),
 CONSTRAINT [PK_DiagnosticRequestLog] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
 CONSTRAINT [UX_DiagnosticRequestLog_RequestID_Unique] UNIQUE NONCLUSTERED 
(
	[RequestUUID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

