CREATE TABLE [dbo].[DocTypeDivisionMapping] (
  [DocumentDivID] [int] IDENTITY,
  [DocumentTypeID] [int] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_DocTypeDivisionMapping] PRIMARY KEY CLUSTERED ([DocumentDivID])
)
ON [PRIMARY]
GO