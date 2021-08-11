CREATE TABLE [dbo].[Risk_Domestic_Additional] (
  [AdditionID] [int] IDENTITY,
  [LineID] [int] NULL,
  [Description] [varchar](100) NULL,
  CONSTRAINT [PK_Risk_Domestic_Additional] PRIMARY KEY CLUSTERED ([AdditionID])
)
ON [PRIMARY]
GO