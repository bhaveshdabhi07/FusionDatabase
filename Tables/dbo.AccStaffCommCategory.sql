CREATE TABLE [dbo].[AccStaffCommCategory] (
  [StaffCommPriceCategoryID] [bigint] IDENTITY,
  [StaffCommID] [bigint] NULL,
  [PriceCategoryID] [bigint] NULL,
  CONSTRAINT [PK_AccStaffCommCategory] PRIMARY KEY CLUSTERED ([StaffCommPriceCategoryID])
)
ON [PRIMARY]
GO