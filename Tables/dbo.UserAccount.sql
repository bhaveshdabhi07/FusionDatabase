CREATE TABLE [dbo].[UserAccount] (
  [UserAccountID] [int] IDENTITY,
  [BankAccountID] [int] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_UserAccount] PRIMARY KEY CLUSTERED ([UserAccountID])
)
ON [PRIMARY]
GO