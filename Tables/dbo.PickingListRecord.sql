CREATE TABLE [dbo].[PickingListRecord] (
  [ID] [int] IDENTITY,
  [Path] [varchar](300) NULL,
  [Name] [varchar](50) NULL,
  [Date] [datetime] NULL,
  [userID] [int] NULL,
  [Imported] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO