CREATE TABLE [dbo].[SPMapping] (
  [SPMappingID] [int] IDENTITY,
  [ModuleID] [int] NULL,
  [SPName] [nvarchar](max) NULL,
  CONSTRAINT [PK_SPMapping] PRIMARY KEY CLUSTERED ([SPMappingID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO