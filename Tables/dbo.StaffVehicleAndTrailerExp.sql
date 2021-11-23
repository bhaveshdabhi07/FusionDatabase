CREATE TABLE [dbo].[StaffVehicleAndTrailerExp] (
  [VehicleAndTrailerExpId] [int] IDENTITY,
  [MakeAndModel] [varchar](5000) NULL,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [Description] [nvarchar](max) NULL,
  [StaffDetailsId] [int] NULL,
  CONSTRAINT [PK_StaffVehicleAndTrailerExp] PRIMARY KEY CLUSTERED ([VehicleAndTrailerExpId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO