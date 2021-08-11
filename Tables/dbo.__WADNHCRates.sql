CREATE TABLE [dbo].[__WADNHCRates] (
  [NHC_Code] [nvarchar](255) NULL,
  [Medical_Type] [nvarchar](255) NULL,
  [Spec_Code] [nvarchar](255) NULL,
  [NHC_Desc] [nvarchar](255) NULL,
  [NHC_Details] [nvarchar](255) NULL,
  [Benefit_Rate] [float] NULL,
  [Prev_Rate] [float] NULL,
  [Date_Changed] [datetime] NULL
)
ON [PRIMARY]
GO