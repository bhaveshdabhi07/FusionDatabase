CREATE TABLE [dbo].[LinkedLookupModules] (
  [LinkedLookupModuleID] [int] IDENTITY,
  [LookupClass] [varchar](500) NULL,
  [ModuleID] [int] NULL,
  [FormName] [varchar](500) NULL,
  [IsLinkedLookup] [bit] NULL,
  [DisplayName] [varchar](5000) NULL,
  [IsSubLinkLookup] [bit] NULL,
  CONSTRAINT [PK_LinkedLookupModules] PRIMARY KEY CLUSTERED ([LinkedLookupModuleID])
)
ON [PRIMARY]
GO