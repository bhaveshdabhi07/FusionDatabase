CREATE TABLE [dbo].[OnlineReqApproval] (
  [ReqOnlineApprovalID] [bigint] IDENTITY,
  [UserID] [bigint] NULL,
  [ForUserID] [bigint] NULL,
  CONSTRAINT [PK__OnlineReqAppro__48E677C5] PRIMARY KEY CLUSTERED ([ReqOnlineApprovalID])
)
ON [PRIMARY]
GO