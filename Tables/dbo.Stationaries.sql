CREATE TABLE [dbo].[Stationaries] (
  [ID] [int] IDENTITY,
  [Name] [varchar](8000) NULL,
  [Description] [nvarchar](max) NULL,
  [AddToEmail] [bit] NULL,
  [IsDefaultAddNew] [bit] NULL,
  [TypeID] [int] NULL,
  [Order] [int] NULL,
  CONSTRAINT [PK_Stationaries] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO