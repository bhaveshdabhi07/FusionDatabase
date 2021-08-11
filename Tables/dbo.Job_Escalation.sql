CREATE TABLE [dbo].[Job_Escalation] (
  [JobEscalationID] [bigint] IDENTITY,
  [ProjectID] [bigint] NULL,
  [ProjectName] [varchar](255) NULL,
  [Company] [varchar](255) NULL,
  [Technician] [varchar](255) NULL,
  [EmailSentDate1] [datetime] NULL,
  [EmailSentDate2] [datetime] NULL,
  [DateModified] [datetime] NULL
)
ON [PRIMARY]
GO