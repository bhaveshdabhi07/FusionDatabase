CREATE TABLE [dbo].[PartDetails] (
  [PartID] [int] IDENTITY,
  [PartTypeID] [int] NULL,
  [Cost] [money] NULL,
  [Desc] [varchar](50) NULL,
  [FleetID] [int] NULL,
  CONSTRAINT [PK_PartDetails] PRIMARY KEY CLUSTERED ([PartID])
)
ON [PRIMARY]
GO