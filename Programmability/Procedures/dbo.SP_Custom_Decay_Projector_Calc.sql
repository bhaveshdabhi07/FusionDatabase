SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
-- =============================================
-- Author:		Jarod Hardouin
-- Create date: 2023/11/27
-- Description:	Calculates the radio active decay from projectors module
-- =============================================
CREATE PROCEDURE [dbo].[SP_Custom_Decay_Projector_Calc] 
	@DocID int = 0, 
	@DocType varchar(max) = 'Projector'
AS
BEGIN
	SET NOCOUNT ON;

	Declare @CurieFactor float = Cast((select Additional8 from AccMANUFACTURE_MATERIALS where LineID = @DocID) as float)

	Declare @MeasurementDate date = (Select Top 1 Additional12 From AccMANUFACTURE_Materials where LineID = @DocID )--@LineID 

	EXEC SP_Custom_Decay_Base_Calc @CurieFactor, @MeasurementDate
END
GO