CREATE TABLE [dbo].[StaffAOD] (
  [AODID] [int] IDENTITY,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateAccepted] [datetime] NULL,
  [DocumentPath] [varchar](max) NULL,
  [StatusID] [int] NULL,
  CONSTRAINT [PK_StaffAOD] PRIMARY KEY CLUSTERED ([AODID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO