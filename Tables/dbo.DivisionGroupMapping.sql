CREATE TABLE [dbo].[DivisionGroupMapping] (
  [DivisionGroupMappingID] [int] IDENTITY,
  [DivisionID] [int] NULL,
  [StaffNoConfigID] [int] NULL,
  CONSTRAINT [PK_DivisionGroupMapping] PRIMARY KEY CLUSTERED ([DivisionGroupMappingID])
)
ON [PRIMARY]
GO