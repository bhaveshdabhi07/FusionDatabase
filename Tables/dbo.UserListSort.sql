CREATE TABLE [dbo].[UserListSort] (
  [ID] [int] IDENTITY,
  [UserID] [int] NULL,
  [ListType] [nvarchar](50) NULL,
  [SortColumn] [nvarchar](50) NULL,
  [SortOrder] [nvarchar](50) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO