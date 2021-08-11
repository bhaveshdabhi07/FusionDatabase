CREATE TABLE [dbo].[UDFMapping] (
  [UDFMappingID] [int] IDENTITY,
  [UDFSubGroupID] [int] NULL,
  [SPName] [nvarchar](max) NULL,
  CONSTRAINT [PK_UDFMapping] PRIMARY KEY CLUSTERED ([UDFMappingID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO