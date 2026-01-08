CREATE TABLE [dbo].[DivisionStaffNoConfig] (
  [StaffNoConfigID] [int] IDENTITY,
  [Prefix] [varchar](10) NULL,
  [StartingNo] [bigint] NULL,
  [IsDisableStaffNo] [bit] NOT NULL DEFAULT (0),
  [LastAllocatedStaffNo] [bigint] NULL,
  CONSTRAINT [PK_DivisionStaffNoConfig] PRIMARY KEY CLUSTERED ([StaffNoConfigID])
)
ON [PRIMARY]
GO