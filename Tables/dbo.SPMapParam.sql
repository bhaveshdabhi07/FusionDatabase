CREATE TABLE [dbo].[SPMapParam] (
  [SPMapParamID] [int] IDENTITY,
  [SPMappingID] [int] NULL,
  [SPParam] [nvarchar](max) NULL,
  [FieldName] [nvarchar](max) NULL,
  CONSTRAINT [PK_SPMapParam] PRIMARY KEY CLUSTERED ([SPMapParamID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO