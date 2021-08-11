CREATE TABLE [dbo].[Risk_TreeView] (
  [NodeID] [int] IDENTITY,
  [ParentNodeID] [int] NULL,
  [Name] [varchar](100) NULL,
  [UseLook] [int] NULL,
  [FormName] [varchar](50) NULL,
  CONSTRAINT [PK_Risk_TreeView] PRIMARY KEY CLUSTERED ([NodeID])
)
ON [PRIMARY]
GO