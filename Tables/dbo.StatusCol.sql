CREATE TABLE [dbo].[StatusCol] (
  [StatusColID] [int] IDENTITY,
  [lookupid] [int] NULL,
  [Colour] [varchar](50) NULL,
  [ColourRef] [int] NULL,
  PRIMARY KEY CLUSTERED ([StatusColID])
)
ON [PRIMARY]
GO