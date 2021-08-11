CREATE TABLE [dbo].[LeaveUserMess] (
  [LeaveUserMessID] [int] IDENTITY NOT FOR REPLICATION,
  [UserID] [int] NULL,
  CONSTRAINT [PK_LeaveUserMess] PRIMARY KEY CLUSTERED ([LeaveUserMessID])
)
ON [PRIMARY]
GO