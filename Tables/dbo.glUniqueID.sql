CREATE TABLE [dbo].[glUniqueID] (
  [Object] [nvarchar](127) NOT NULL,
  [ElemName] [nvarchar](127) NOT NULL,
  [Code] [nvarchar](127) NOT NULL,
  [LastUsedID] [int] NOT NULL CONSTRAINT [DF_glUniqueID_LastUsedID] DEFAULT (0),
  CONSTRAINT [PK_glUniqueID] PRIMARY KEY CLUSTERED ([Object], [ElemName], [Code])
)
ON [PRIMARY]
GO