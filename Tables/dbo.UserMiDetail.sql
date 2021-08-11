CREATE TABLE [dbo].[UserMiDetail] (
  [UserMiDetailID] [int] IDENTITY,
  [UserLevelID] [int] NULL,
  [Editable] [varchar](8000) NULL,
  [configType] [varchar](50) NULL,
  CONSTRAINT [PK_UserMiDetail] PRIMARY KEY CLUSTERED ([UserMiDetailID])
)
ON [PRIMARY]
GO