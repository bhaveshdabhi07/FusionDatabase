CREATE TABLE [dbo].[UDFMapParam] (
  [UDFMapParamID] [int] IDENTITY,
  [UDFMappingID] [int] NULL,
  [ParamName] [nvarchar](max) NULL,
  [CustomFieldID] [int] NULL,
  CONSTRAINT [PK_UDFMapParam] PRIMARY KEY CLUSTERED ([UDFMapParamID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO