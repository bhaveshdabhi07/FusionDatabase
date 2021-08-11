CREATE TABLE [dbo].[Priority] (
  [PriorityID] [int] IDENTITY NOT FOR REPLICATION,
  [PriorityType] [varchar](50) NULL,
  [Actionid] [int] NULL,
  [Number] [int] NULL,
  [IsDefault] [bit] NULL,
  CONSTRAINT [PK_Priority] PRIMARY KEY CLUSTERED ([PriorityID])
)
ON [PRIMARY]
GO