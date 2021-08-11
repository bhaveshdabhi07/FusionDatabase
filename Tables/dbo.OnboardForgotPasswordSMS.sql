CREATE TABLE [dbo].[OnboardForgotPasswordSMS] (
  [OnboardForgotPasswordSMSID] [int] IDENTITY,
  [UserID] [int] NULL,
  [Token] [nvarchar](max) NULL,
  [RequestDate] [datetime] NULL,
  [isSent] [bit] NULL,
  [PasswordType] [nvarchar](10) NULL,
  [ProblemID] [bit] NULL,
  [SetTime] [datetime] NULL,
  CONSTRAINT [PK_OnboardForgotPasswordSMS] PRIMARY KEY CLUSTERED ([OnboardForgotPasswordSMSID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO