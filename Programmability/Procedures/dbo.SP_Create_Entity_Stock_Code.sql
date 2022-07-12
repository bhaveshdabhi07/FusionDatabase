SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_Create_Entity_Stock_Code] 
(
	@EntityID int,
	@FusionStockCode varchar(MAX),
	@CustomStockCode varchar(MAX),
	@Description varchar(MAX)
)
AS
	SET NOCOUNT ON
	SET ANSI_WARNINGS OFF

	--Created by		:	Mrugendra (Yogesh) Bhure
	--Created date		:	2022/06/12 05:34
	--Last modified by	:	
	--Last modified		:	

	-- Check if the custom stock code already exists, insert if it does not
	if not exists (select Top 1 EntityStockCodeID from 
		EntityStockCode ESC 
		Where ESC.EntityID = @EntityID AND ESC.EntityStockCode = @CustomStockCode
		) 
	Begin
		Insert into EntityStockCode(EntityID, StockID, EntityStockCode, EntityStockDescription)
			Select Top 1 @EntityID, STK.StockID, @CustomStockCode, @Description 
			From AccStock STK 
			Where STK.StockCode = @FusionStockCode
	End

	SET NOCOUNT OFF
	SET ANSI_WARNINGS ON
GO