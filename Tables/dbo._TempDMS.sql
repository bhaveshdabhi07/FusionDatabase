CREATE TABLE [dbo].[_TempDMS] (
  [FileID] [nvarchar](1000) NOT NULL,
  [sFileName] [nvarchar](1000) NULL,
  [FileData] [varbinary](max) NULL,
  CONSTRAINT [PK___TempDMS__6F0F989F2F9C7265] PRIMARY KEY CLUSTERED ([FileID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO