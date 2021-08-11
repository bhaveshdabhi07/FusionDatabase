CREATE TYPE [dbo].[StaffDocType] AS TABLE (
  [StaffDocId] [int] NOT NULL,
  [StaffDetailId] [int] NULL,
  [LabelName] [nvarchar](max) NULL,
  [FileName] [nvarchar](max) NULL,
  [Description] [nvarchar](max) NULL,
  [DocumentTypeId] [int] NULL,
  [DateAdded] [datetime] NULL
)
GO