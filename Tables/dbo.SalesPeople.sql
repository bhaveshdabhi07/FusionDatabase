CREATE TABLE [dbo].[SalesPeople] (
  [SPersonID] [int] IDENTITY,
  [FirstName] [varchar](50) NULL,
  [Surname] [varchar](50) NULL,
  [TelNo1] [varchar](50) NULL,
  [Address] [varchar](50) NULL,
  [CampaignID] [int] NULL,
  [SysproID] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([SPersonID])
)
ON [PRIMARY]
GO