CREATE TABLE [dbo].[RoutePlanner] (
  [RouteID] [int] IDENTITY,
  [UserID] [int] NULL,
  [WaypointID] [int] NULL,
  [WRank] [int] NULL,
  [EntityContactID] [int] NULL,
  [SubscriptionID] [int] NULL,
  [RouteCode] [varchar](50) NULL,
  CONSTRAINT [PK_RoutePlanner] PRIMARY KEY CLUSTERED ([RouteID])
)
ON [PRIMARY]
GO