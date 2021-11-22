CREATE TABLE [dbo].[StaffReference] (
  [StaffReferenceId] [int] IDENTITY,
  [StaffDetailId] [int] NULL,
  [RefereeName] [nvarchar](100) NULL,
  [Company] [nvarchar](50) NULL,
  [ContactNo] [nvarchar](50) NULL,
  [Designation] [nvarchar](max) NULL,
  [DesignationId] [int] NULL,
  [CellNo] [nvarchar](max) NULL,
  [FilePath] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffReference] PRIMARY KEY CLUSTERED ([StaffReferenceId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO