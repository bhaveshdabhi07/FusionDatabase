CREATE TABLE [dbo].[LIABILITY_FEES] (
  [LineID] [int] IDENTITY,
  [DocID] [bigint] NULL,
  [CreatedBy] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [Description] [nvarchar](max) NULL,
  [FeeTypeID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [StatusID] [int] NULL,
  [Amount] [float] NULL,
  CONSTRAINT [PK_LIABILITY_FEES] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO