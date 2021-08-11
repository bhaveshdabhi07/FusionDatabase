CREATE TABLE [dbo].[ProcessFlowServiceLog] (
  [ProcessID] [int] IDENTITY,
  [Action] [varchar](50) NULL,
  [sArea] [varchar](50) NULL,
  [InitialStatusID] [int] NULL,
  [NewStatusID] [int] NULL,
  [EntityContactID] [int] NULL,
  [LeadID] [int] NULL,
  [EntityID] [int] NULL,
  [UserID] [int] NULL,
  [PkIdField] [int] NULL,
  [delimitedEmails] [varchar](8000) NULL,
  [EmailBodyText] [varchar](8000) NULL,
  [FromEmail] [varchar](50) NULL,
  [Heading] [varchar](50) NULL,
  [FormName] [varchar](50) NULL,
  [FormID] [int] NULL,
  [TemplateID] [int] NULL,
  [DateInserted] [datetime] NULL,
  [Executed] [bit] NULL,
  [ExecuteDate] [datetime] NULL,
  [Cell] [varchar](150) NULL,
  [SMSTemplateBody] [varchar](1000) NULL,
  CONSTRAINT [PK_ProcessFlowServiceLog] PRIMARY KEY CLUSTERED ([ProcessID])
)
ON [PRIMARY]
GO