CREATE TABLE [dbo].[MapCust] (
  [MapCustID] [int] IDENTITY,
  [Alias] [varchar](50) NULL,
  [Caption] [varchar](50) NULL,
  [Comment] [varchar](500) NULL,
  [Section] [varchar](50) NULL,
  [Type] [int] NULL,
  [Table] [varchar](50) NULL,
  [Class] [varchar](50) NULL,
  [Visible] [bit] NULL,
  PRIMARY KEY CLUSTERED ([MapCustID])
)
ON [PRIMARY]
GO