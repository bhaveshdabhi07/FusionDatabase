CREATE TABLE [dbo].[StaffDocument] (
  [StaffDocumentID] [int] IDENTITY NOT FOR REPLICATION,
  [StaffID] [int] NULL,
  [EntityContactID] [int] NULL,
  [Name] [nvarchar](300) NULL,
  [Path] [nvarchar](500) NULL,
  [DocTypeID] [int] NULL,
  [Keywords] [varchar](200) NULL,
  [ModuleID] [int] NULL,
  CONSTRAINT [PK_StaffDocument] PRIMARY KEY CLUSTERED ([StaffDocumentID])
)
ON [PRIMARY]
GO