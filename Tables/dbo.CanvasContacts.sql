CREATE TABLE [dbo].[CanvasContacts] (
  [CanvasContactID] [int] IDENTITY NOT FOR REPLICATION,
  [CanvasID] [int] NULL,
  [FirstName] [varchar](50) NULL,
  [Surname] [varchar](100) NULL,
  [Phone1] [varchar](50) NULL,
  [Cell] [varchar](50) NULL,
  [Email] [varchar](100) NULL
)
ON [PRIMARY]
GO