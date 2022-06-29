CREATE TABLE [dbo].[NHCRate] (
  [NHCRateID] [int] IDENTITY,
  [NHCCode] [varchar](2000) NULL,
  [MedicalTypeID] [int] NULL,
  [MedicalSpecialityID] [int] NULL,
  [NHCDesc] [varchar](5000) NULL,
  [CurrentRate] [float] NULL,
  [PrevRate] [float] NULL,
  [DateChanged] [datetime] NULL,
  [NHCDetails] [nvarchar](max) NULL,
  [EffectiveDate] [datetime] NULL,
  [Rate2009] [float] NULL,
  CONSTRAINT [PK_NHCRate] PRIMARY KEY CLUSTERED ([NHCRateID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO