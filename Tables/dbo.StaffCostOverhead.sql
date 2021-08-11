CREATE TABLE [dbo].[StaffCostOverhead] (
  [StaffCostOverheadID] [int] IDENTITY,
  [Period] [datetime] NULL,
  [OverheadAmtPerPerson] [money] NULL,
  CONSTRAINT [PK_StaffCostOverhead] PRIMARY KEY CLUSTERED ([StaffCostOverheadID])
)
ON [PRIMARY]
GO