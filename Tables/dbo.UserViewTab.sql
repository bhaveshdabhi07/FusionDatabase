CREATE TABLE [dbo].[UserViewTab] (
  [ID] [int] IDENTITY,
  [Type] [varchar](50) NULL,
  [TabName] [varchar](8000) NULL,
  [Visible] [bit] NULL,
  [Title] [varchar](8000) NULL,
  [Position] [int] NULL,
  CONSTRAINT [PK_UserViewTab] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO