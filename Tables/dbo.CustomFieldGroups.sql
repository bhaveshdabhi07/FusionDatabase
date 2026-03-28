CREATE TABLE [dbo].[CustomFieldGroups] (
  [ID] [int] IDENTITY,
  [GroupID] [int] NULL,
  [IsEditable] [bit] NOT NULL DEFAULT (0),
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[CustomFieldGroups]
  ADD CONSTRAINT [FK_CustomFieldGroups_name] FOREIGN KEY ([GroupID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO