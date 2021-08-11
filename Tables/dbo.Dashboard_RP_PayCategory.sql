CREATE TABLE [dbo].[Dashboard_RP_PayCategory] (
  [Description] [varchar](500) NULL,
  [ValueFrom] [money] NULL,
  [ValueTo] [money] NULL,
  [PayCatID] [int] IDENTITY,
  [Category_Name] [varchar](8000) NULL,
  CONSTRAINT [PK_Dashboard_RP_PayCategory] PRIMARY KEY CLUSTERED ([PayCatID])
)
ON [PRIMARY]
GO