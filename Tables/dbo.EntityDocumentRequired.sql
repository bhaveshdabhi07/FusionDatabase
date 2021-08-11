CREATE TABLE [dbo].[EntityDocumentRequired] (
  [DocReqID] [int] IDENTITY,
  [DocTypeID] [int] NULL,
  [FormID] [int] NULL,
  [ReqNum] [int] NULL,
  [IsOnceOff] [bit] NULL,
  CONSTRAINT [PK_EntityDocumentRequired] PRIMARY KEY CLUSTERED ([DocReqID])
)
ON [PRIMARY]
GO