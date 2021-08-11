CREATE TABLE [dbo].[JobEmail] (
  [JobReportMailID] [int] IDENTITY,
  [DateCreated] [datetime] NULL CONSTRAINT [DF_JobEmail_DateCreated] DEFAULT (getdate()),
  [IsSent] [bit] NULL,
  [DateSent] [datetime] NULL,
  [JobID] [bigint] NOT NULL,
  CONSTRAINT [PK_JobEmail] PRIMARY KEY CLUSTERED ([JobReportMailID])
)
ON [PRIMARY]
GO