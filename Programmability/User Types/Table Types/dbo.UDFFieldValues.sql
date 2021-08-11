CREATE TYPE [dbo].[UDFFieldValues] AS TABLE (
  [EntityID] [int] NOT NULL,
  [CustomFielD] [int] NOT NULL,
  [Value] [nvarchar](max) NULL,
  [CustomForm] [int] NULL,
  [CapturedType] [int] NULL
)
GO