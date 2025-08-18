CREATE TABLE [dbo].[AccTaxType] (
  [TaxTypeID] [int] IDENTITY,
  [TaxTypeName] [varchar](50) NULL,
  [TaxPercentage] [decimal](18, 4) not NULL CONSTRAINT [DF_AccTaxType_TaxPercentage] DEFAULT (0),
  [IsDefault] [bit] not NULL CONSTRAINT [DF_AccTaxType_IsDefault] DEFAULT (0),
  [InputGLCodeID] [int] NULL,
  [OutputGLCodeID] [int] NULL,
  [InputTaxReportGroupID] [int] NULL,
  [OutputTaxReportGroupID] [int] NULL,
  CONSTRAINT [PK_AccTaxType] PRIMARY KEY CLUSTERED ([TaxTypeID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccTaxType]
  ADD CONSTRAINT [FK_AccTaxType_InputGLCodeID] FOREIGN KEY ([InputGLCodeID]) REFERENCES [dbo].[AccGLCode] ([GLCodeID])
GO

ALTER TABLE [dbo].[AccTaxType]
  ADD CONSTRAINT [FK_AccTaxType_OutputGLCodeID] FOREIGN KEY ([OutputGLCodeID]) REFERENCES [dbo].[AccGLCode] ([GLCodeID])
GO

ALTER TABLE [dbo].[AccTaxType]
  ADD CONSTRAINT [FK_AccTaxType_InputTaxReportGroupID] FOREIGN KEY ([InputTaxReportGroupID]) REFERENCES [dbo].[AccTaxReportGroup] ([TaxReportGroupID])
GO

ALTER TABLE [dbo].[AccTaxType]
  ADD CONSTRAINT [FK_AccTaxType_OutputTaxReportGroupID] FOREIGN KEY ([OutputTaxReportGroupID]) REFERENCES [dbo].[AccTaxReportGroup] ([TaxReportGroupID])
GO