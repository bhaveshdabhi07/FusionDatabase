CREATE TABLE [dbo].[AutomatedReport] (
  [AutomatedReportID] [bigint] NOT NULL,
  [ReportName] [varchar](255) NULL,
  [BaseReportStorecProcedure] [varchar](500) NULL,
  [ReportInterval] [int] NULL,
  [ReportStartDate] [datetime] NULL,
  [DateCreated] [datetime] NULL,
  [LastDateSent] [datetime] NULL,
  [LastStatus] [varchar](100) NULL,
  CONSTRAINT [PK_AutomatedReport] PRIMARY KEY CLUSTERED ([AutomatedReportID])
)
ON [PRIMARY]
GO