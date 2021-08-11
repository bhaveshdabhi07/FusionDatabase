CREATE TABLE [dbo].[AccDutyTax] (
  [DutyTaxID] [bigint] IDENTITY,
  [HeadingCode] [varchar](100) NULL,
  [ArticleDescription] [varchar](4000) NULL,
  [CalculatedOnUOM] [int] NULL,
  [TaxDutyPerc] [float] NULL,
  [GLCodeID] [int] NULL,
  [IsDuty] [bit] NULL,
  CONSTRAINT [PK_AccDutyTax] PRIMARY KEY CLUSTERED ([DutyTaxID])
)
ON [PRIMARY]
GO