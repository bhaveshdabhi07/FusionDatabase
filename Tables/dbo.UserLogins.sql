CREATE TABLE [dbo].[UserLogins] (
  [UserLoginID] [int] IDENTITY,
  [UserID] [int] NULL,
  [MachineName] [varchar](50) NULL,
  CONSTRAINT [PK_UserLogins] PRIMARY KEY CLUSTERED ([UserLoginID])
)
ON [PRIMARY]
GO