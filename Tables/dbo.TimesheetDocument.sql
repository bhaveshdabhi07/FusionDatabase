CREATE TABLE [dbo].[TimesheetDocument] (
  [TimesheetDocumentID] [int] IDENTITY,
  [UserID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [CreatedDate] [datetime] NULL,
  [DocumentFile] [varchar](8000) NULL,
  CONSTRAINT [PK_TimesheetDocument] PRIMARY KEY CLUSTERED ([TimesheetDocumentID])
)
ON [PRIMARY]
GO