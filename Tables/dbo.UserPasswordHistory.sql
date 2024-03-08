CREATE TABLE [dbo].[UserPasswordHistory] (
  [ID] [int] IDENTITY,
  [UserID] [int] NOT NULL,
  [OldPassword] [nvarchar](max) NOT NULL,
  [DateModified] [datetime] NOT NULL,
  [ModifiedBy] [int] NOT NULL,
  CONSTRAINT [PK_UserPasswordHistory] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO