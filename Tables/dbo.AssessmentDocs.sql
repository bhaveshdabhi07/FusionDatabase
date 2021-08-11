CREATE TABLE [dbo].[AssessmentDocs] (
  [documentid] [int] IDENTITY NOT FOR REPLICATION,
  [assessmentid] [int] NULL,
  [path] [varchar](50) NULL,
  [doctype] [varchar](50) NULL,
  [name] [varchar](50) NULL
)
ON [PRIMARY]
GO