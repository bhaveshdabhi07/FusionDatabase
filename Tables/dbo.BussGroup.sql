CREATE TABLE [dbo].[BussGroup] (
  [BussGroupID] [int] IDENTITY,
  [BussCatID] [int] NULL,
  [Description] [varchar](255) NULL,
  PRIMARY KEY CLUSTERED ([BussGroupID])
)
ON [PRIMARY]
GO