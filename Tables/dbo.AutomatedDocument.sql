CREATE TABLE [dbo].[AutomatedDocument] (
  [AutomatedDocumentID] [bigint] NOT NULL,
  [FusionPrinterParams] [varchar](8000) NULL,
  [DateCreated] [datetime] NULL,
  [UserID] [bigint] NULL,
  [IsSent] [bit] NULL,
  [DateSent] [datetime] NULL,
  [Status] [varchar](100) NULL,
  CONSTRAINT [PK_AutomatedDocument] PRIMARY KEY CLUSTERED ([AutomatedDocumentID])
)
ON [PRIMARY]
GO