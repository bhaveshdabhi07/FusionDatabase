CREATE TABLE [dbo].[StaffRef] (
  [StaffRefId] [int] IDENTITY,
  [StaffId] [int] NULL,
  [RefereeName] [nvarchar](100) NULL,
  [Company] [nvarchar](50) NULL,
  [ContactNo] [nvarchar](50) NULL,
  [Designation] [nvarchar](max) NULL,
  [CellNo] [nvarchar](max) NULL,
  [FilePath] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffRef] PRIMARY KEY CLUSTERED ([StaffRefId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO