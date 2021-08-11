CREATE TABLE [dbo].[AccTaxReportGroup] (
  [TaxReportGroupID] [int] IDENTITY,
  [GroupCode] [varchar](10) NULL,
  [MainHeading] [varchar](255) NULL,
  [GroupHeading] [varchar](255) NULL,
  [GroupDescription] [varchar](500) NULL,
  [IsOutputTax] [bit] NULL,
  CONSTRAINT [PK_TaxReportGroup] PRIMARY KEY CLUSTERED ([TaxReportGroupID])
)
ON [PRIMARY]
GO