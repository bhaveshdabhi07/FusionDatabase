CREATE TABLE [dbo].[_ActionTemp] (
  [CompanyName] [varchar](max) NULL,
  [FirstName] [varchar](max) NULL,
  [Surname] [varchar](max) NULL,
  [Email] [varchar](max) NULL,
  [TelephoneNumber] [varchar](max) NULL,
  [ActionGroup] [varchar](max) NULL,
  [ActionType] [varchar](max) NULL,
  [Message] [varchar](max) NULL,
  [AnonymousPage] [bit] NULL,
  [DivID] [int] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO