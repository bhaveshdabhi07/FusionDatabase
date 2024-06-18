CREATE TABLE [dbo].[PowerBIReportFolderMapping] (
  [FolderMappingID] [int] IDENTITY,
  [FolderID] [int] NULL,
  [SubFolderID] [int] NULL,
  [BIReportID] [int] NULL,
  CONSTRAINT [PK_PowerBIReportFolderMapping] PRIMARY KEY CLUSTERED ([FolderMappingID])
)
ON [PRIMARY]
GO