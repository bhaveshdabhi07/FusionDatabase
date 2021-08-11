CREATE TABLE [dbo].[AccTaxType] (
  [TaxTypeID] [int] IDENTITY,
  [TaxTypeName] [varchar](50) NULL,
  [TaxPercentage] [decimal](18, 4) NULL,
  [IsDefault] [bit] NULL,
  [InputGLCodeID] [int] NULL,
  [OutputGLCodeID] [int] NULL,
  [InputTaxReportGroupID] [int] NULL,
  [OutputTaxReportGroupID] [int] NULL,
  CONSTRAINT [PK_AccTaxType] PRIMARY KEY CLUSTERED ([TaxTypeID])
)
ON [PRIMARY]
GO