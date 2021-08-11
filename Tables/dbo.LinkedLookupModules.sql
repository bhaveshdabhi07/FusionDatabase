CREATE TABLE [dbo].[LinkedLookupModules] (
  [LinkedLookupModuleID] [int] IDENTITY,
  [LookupClass] [varchar](500) NULL,
  [ModuleID] [int] NULL,
  [FormName] [varchar](500) NULL,
  [IsLinkedLookup] [bit] NULL,
  CONSTRAINT [PK_LinkedLookupModules] PRIMARY KEY CLUSTERED ([LinkedLookupModuleID])
)
ON [PRIMARY]
GO