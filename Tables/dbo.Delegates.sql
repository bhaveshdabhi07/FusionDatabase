CREATE TABLE [dbo].[Delegates] (
  [delegateid] [int] IDENTITY,
  [entityid] [int] NULL,
  [entitycontactid] [int] NULL,
  [seminarid] [int] NULL,
  PRIMARY KEY CLUSTERED ([delegateid])
)
ON [PRIMARY]
GO