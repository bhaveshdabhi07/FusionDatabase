CREATE TABLE [dbo].[StaffAODLineItems] (
  [AODLineID] [int] IDENTITY,
  [AODID] [int] NULL,
  [ReasonForDeducation] [nvarchar](max) NULL,
  [Qty] [float] NULL,
  [PriceIncVat] [float] NULL,
  CONSTRAINT [PK_StaffAODLineItems] PRIMARY KEY CLUSTERED ([AODLineID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO