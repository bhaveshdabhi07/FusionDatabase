CREATE TABLE [dbo].[schedCalSettings] (
  [SchedCalColorID] [int] IDENTITY NOT FOR REPLICATION,
  [RHW] [float] NULL,
  [CW] [float] NULL,
  [userID] [char](10) NULL,
  [MColor] [int] NULL,
  [PColor] [int] NULL,
  [WColor] [int] NULL,
  [WFColor] [int] NULL,
  [DColor] [int] NULL,
  [BColor] [int] NULL,
  [BFColor] [int] NULL
)
ON [PRIMARY]
GO