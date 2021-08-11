CREATE TABLE [dbo].[CustomColumns] (
  [CustomColID] [int] IDENTITY,
  [ColName] [varchar](50) NULL,
  [ColCaption] [varchar](50) NULL,
  CONSTRAINT [PK_CustomColumns] PRIMARY KEY CLUSTERED ([CustomColID])
)
ON [PRIMARY]
GO