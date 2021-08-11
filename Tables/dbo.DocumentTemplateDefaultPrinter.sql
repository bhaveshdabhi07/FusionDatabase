CREATE TABLE [dbo].[DocumentTemplateDefaultPrinter] (
  [DocumentTemplateDefaultPrinterID] [int] IDENTITY,
  [DivisionID] [int] NULL,
  [DocumentTemplateID] [int] NULL,
  [DefaultPrinterName] [varchar](4000) NULL,
  CONSTRAINT [PK_DocumentTemplateDefaultPrinter] PRIMARY KEY CLUSTERED ([DocumentTemplateDefaultPrinterID])
)
ON [PRIMARY]
GO