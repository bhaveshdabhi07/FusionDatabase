CREATE TABLE [dbo].[DocUserSecuirity] (
  [userdocID] [int] IDENTITY NOT FOR REPLICATION,
  [userid] [int] NULL,
  [DocID] [int] NULL,
  CONSTRAINT [PK_DocUserSecuirity] PRIMARY KEY CLUSTERED ([userdocID])
)
ON [PRIMARY]
GO