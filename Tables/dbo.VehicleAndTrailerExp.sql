CREATE TABLE [dbo].[VehicleAndTrailerExp] (
  [VehicleAndTrailerExperianceId] [int] IDENTITY,
  [StaffID] [int] NULL,
  [MakeAndModel] [varchar](5000) NULL,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [Description] [nvarchar](max) NULL,
  CONSTRAINT [PK_VehicleAndTrailerExp] PRIMARY KEY CLUSTERED ([VehicleAndTrailerExperianceId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO