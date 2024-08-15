CREATE TABLE [dbo].[DisplaySalesPipeline] (
  [DisplaySalesPipelineID] [int] IDENTITY,
  [UserID] [int] NULL,
  [Column] [nvarchar](4000) NULL,
  [PageType] [nvarchar](50) NULL,
  [IsHidden] [bit] NULL,
  [Position] [int] NULL,
  [RoleID] [int] NULL,
  [IsHidden2] [bit] NULL,
  [IsHidden3] [bit] NULL,
  [TypeID] [int] NULL,
  CONSTRAINT [PK_DisplaySalesPipeline] PRIMARY KEY CLUSTERED ([DisplaySalesPipelineID])
)
ON [PRIMARY]
GO