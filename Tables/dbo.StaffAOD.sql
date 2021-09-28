CREATE TABLE [dbo].[StaffAOD] (
  [AODID] [int] IDENTITY,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateAccepted] [datetime] NULL,
  CONSTRAINT [PK_StaffAOD] PRIMARY KEY CLUSTERED ([AODID])
)
ON [PRIMARY]
GO