CREATE TABLE [dbo].[StaffDisciplinaryCharge] (
  [StaffDisciplinaryChargeID] [int] IDENTITY,
  [StaffDisciplinaryID] [int] NOT NULL,
  [CategoryDescriptionID] [int] NULL,
  [OffenceID] [int] NULL,
  [OffenceDescriptionID] [int] NULL,
  [FirstOffenceID] [int] NULL,
  [SecondOffenceID] [int] NULL,
  [ThirdOffenceID] [int] NULL,
  [FourthOffenceID] [int] NULL,
  CONSTRAINT [PK_StaffDisciplinaryCharge] PRIMARY KEY CLUSTERED ([StaffDisciplinaryChargeID])
)
ON [PRIMARY]
GO