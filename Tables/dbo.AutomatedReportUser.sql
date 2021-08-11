CREATE TABLE [dbo].[AutomatedReportUser] (
  [AutomatedReportUserID] [bigint] NOT NULL,
  [AutomatedReportID] [bigint] NULL,
  [UserID] [bigint] NULL,
  [DateCreated] [datetime] NULL,
  CONSTRAINT [PK_AutomatedReportUser] PRIMARY KEY CLUSTERED ([AutomatedReportUserID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AutomatedReportUser]
  ADD CONSTRAINT [FK_AutomatedReportUser_AutomatedReport] FOREIGN KEY ([AutomatedReportID]) REFERENCES [dbo].[AutomatedReport] ([AutomatedReportID])
GO