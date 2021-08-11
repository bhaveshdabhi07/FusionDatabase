CREATE TABLE [dbo].[SearchDetails] (
  [searchid] [int] IDENTITY NOT FOR REPLICATION,
  [UserId] [int] NULL,
  [FormName] [varchar](300) NULL,
  [ControlName] [varchar](300) NULL,
  [SearchValue] [varchar](300) NULL,
  [Checked] [bit] NULL,
  CONSTRAINT [PK_SearchDetails] PRIMARY KEY CLUSTERED ([searchid])
)
ON [PRIMARY]
GO