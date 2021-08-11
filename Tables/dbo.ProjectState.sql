CREATE TABLE [dbo].[ProjectState] (
  [ProjectStateID] [int] IDENTITY NOT FOR REPLICATION,
  [ProjectState] [varchar](50) NULL,
  [IsDefault] [bit] NULL,
  [Colour] [varchar](50) NULL,
  CONSTRAINT [PK_ProjectState] PRIMARY KEY CLUSTERED ([ProjectStateID])
)
ON [PRIMARY]
GO