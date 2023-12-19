CREATE TABLE [dbo].[DivisionStaffNoConfig] (
  [StaffNoConfigID] [int] IDENTITY,
  [Prefix] [varchar](10) NULL,
  [StartingNo] [bigint] NULL,
  CONSTRAINT [PK_DivisionStaffNoConfig] PRIMARY KEY CLUSTERED ([StaffNoConfigID])
)
ON [PRIMARY]
GO