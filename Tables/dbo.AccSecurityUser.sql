CREATE TABLE [dbo].[AccSecurityUser] (
  [SecurityUserID] [int] IDENTITY,
  [SecurityID] [int] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK__AccSecur__AF007F2AD1B82E9F] PRIMARY KEY CLUSTERED ([SecurityUserID])
)
ON [PRIMARY]
GO