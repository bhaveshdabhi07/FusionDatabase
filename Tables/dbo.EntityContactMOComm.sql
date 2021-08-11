CREATE TABLE [dbo].[EntityContactMOComm] (
  [EntityContactMOCommID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [MOCommID] [int] NULL,
  CONSTRAINT [PK_EntityContactMOComm] PRIMARY KEY CLUSTERED ([EntityContactMOCommID])
)
ON [PRIMARY]
GO