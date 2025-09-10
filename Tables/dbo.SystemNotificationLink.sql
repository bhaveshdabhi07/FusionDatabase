CREATE TABLE [dbo].[SystemNotificationLink] (
  [ID] [int] IDENTITY,
  [SystemNotificationID] [int] NULL,
  [LeadID] [int] NULL,
  [FleetID] [int] NULL,
  [ProjectID] [int] NULL,
  [TicketID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[SystemNotificationLink]
  ADD CONSTRAINT [FK_SystemNotificationLink_fleet] FOREIGN KEY ([FleetID]) REFERENCES [dbo].[FleetDetails] ([fleetID])
GO

ALTER TABLE [dbo].[SystemNotificationLink]
  ADD CONSTRAINT [FK_SystemNotificationLink_Lead] FOREIGN KEY ([LeadID]) REFERENCES [dbo].[LeadDetails] ([LeadID])
GO

ALTER TABLE [dbo].[SystemNotificationLink]
  ADD CONSTRAINT [FK_SystemNotificationLink_Notification] FOREIGN KEY ([SystemNotificationID]) REFERENCES [dbo].[SystemNotification] ([ID])
GO

ALTER TABLE [dbo].[SystemNotificationLink]
  ADD CONSTRAINT [FK_SystemNotificationLink_project] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[SystemNotificationLink]
  ADD CONSTRAINT [FK_SystemNotificationLink_ticket] FOREIGN KEY ([TicketID]) REFERENCES [dbo].[Tickets] ([ticketID])
GO