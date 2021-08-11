CREATE TABLE [dbo].[TreeChildNodes] (
  [TreeChildID] [int] IDENTITY,
  [TreeParentID] [int] NULL,
  [FormID] [int] NULL,
  [FormName] [varchar](50) NULL,
  [DisplayName] [varchar](50) NULL
)
ON [PRIMARY]
GO