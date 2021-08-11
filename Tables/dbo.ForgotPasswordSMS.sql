CREATE TABLE [dbo].[ForgotPasswordSMS] (
  [ForgotPasswordSMSID] [int] IDENTITY,
  [UserID] [int] NULL,
  [Token] [nvarchar](max) NULL,
  [RequestDate] [datetime] NULL,
  [isSent] [bit] NULL,
  [PasswordType] [nvarchar](10) NULL,
  [ProblemID] [bit] NULL,
  [SetTime] [datetime] NULL,
  CONSTRAINT [PK_ForgotPasswordSMS] PRIMARY KEY CLUSTERED ([ForgotPasswordSMSID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO