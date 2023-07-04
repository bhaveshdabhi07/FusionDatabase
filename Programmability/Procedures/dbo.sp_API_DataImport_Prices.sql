SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[sp_API_DataImport_Prices]
(
	 @Code 			 	varchar(max),
	 @Description	 	varchar(max),
	 @PriceCategory 	 	varchar(max),
	 @CostPriceEx	 	varchar(max),
	 @ValidToDate	 	datetime,
	 @ValidFromDate	 	datetime,
	 @DivisionId		 	bigint,
	 @NeverExpire	 	bit,
	 @IsMarginBased	 	bit,
	 @CalcPriceUsing  	varchar(max),
	 @Markup 		 	money, --decimal(19,2),
	 @PriceCategoryID 	bigint ,
	 @SupplierID 	 	bigint ,
	 @UseLandedCost 	 	bit ,
	 @UseCostPlusMethod  bit,
	 @CostPriceExBuffer  money,
	 @WastePerc			varchar(20),
	 @sellingpriceEx 	money,
	 @MinSellingPriceEx  money,
	 @IsForexDependant	bit,
	 @ExchangeRateID		bigint,
	 @ForexBasePrice		money,
	 @PriceFromDocTotals bit,
	 @CalcPriceUsingPerc varchar(max)--decimal
)
AS
/*
declare @Code 			 	varchar(max);
declare @Description	 	varchar(max);
declare @PriceCategory 	 	varchar(max);
declare @CostPriceEx	 	varchar(max);
declare @ValidToDate	 	datetime;
declare @ValidFromDate	 	datetime;
declare @DivisionId		 	bigint;
declare @NeverExpire	 	bit;
declare @IsMarginBased	 	bit;
declare @CalcPriceUsing  	varchar(max);
declare @Markup 		 	decimal(19,2);
declare @PriceCategoryID 	bigint ;
declare @SupplierID 	 	bigint ;
declare @UseLandedCost 	 	bit ;
declare @UseCostPlusMethod  bit;
declare @CostPriceExBuffer  money;
declare @WastePerc			decimal	;
declare @sellingpriceEx 	money;
declare @MinSellingPriceEx  money;
declare @IsForexDependant	bit;
declare @ExchangeRateID		bigint;
declare @ForexBasePrice		money;
declare @PriceFromDocTotals bit 
declare @CalcPriceUsingPerc decimal;
*/

declare @StockID bigint  ;
declare @ForExMultiplier decimal;
declare @IsContract bit = 0;
declare @Ratio decimal;
declare @TotalCost money;


declare @SQL NVARCHAR(MAX);
declare @ParamDefinition NVARCHAR(500);
declare @TotalMaterialCost money;
declare @TotalSellingPrice money;

declare @MinSellingPerc decimal(19,2); 
declare @SellingPriceFromComponents varchar(20);

--SET @Code = 'CIMCB150';
--SET @PriceCategoryID=0;
--SET @Description = 'CIM CHAINSAW';
--SET @CostPriceEx = 698.11;


SELECT Top 1 @StockID = stk.StockID from AccStock stk
left join (select StockId, SupplierStockCode from AccStockPrice) pr
on stk.StockID = pr.StockId 
WHERE (  pr.SupplierStockCode = @Code ) OR StockCode = @Code 

/*
select top 1 @SQL = [View] from [Views] where class='CV_AccSTOCK_Components'

SET @SQL = 'SELECT @TotalMaterialCostOUT = SUM(cast(IsNull([Material Cost],0) as money)), @TotalSellingPriceOUT = SUM(cast(IsNull([Selling Price],0) as money)) From (' +  REPLACE(@SQL,'{where}',' WHERE PriStockID = ' + Convert(varchar, @StockID) ) + ') As QSV'

SET @ParamDefinition = '@TotalMaterialCostOUT money OUTPUT, @TotalSellingPriceOUT money OUTPUT';
EXECUTE SP_EXECUTESQL @SQL, @ParamDefinition, @TotalMaterialCostOUT=@TotalMaterialCost OUTPUT, @TotalSellingPriceOUT= @TotalSellingPrice OUTPUT;
SET @CostPriceEx	= @TotalMaterialCost
SET @sellingpriceEx = @TotalSellingPrice
*/

if(@StockID is null) 
begin
	declare @msg varchar(max) =concat('The stock item with code ', @code , ' does not exist.');
	THROW 51000, @msg , 1
end

	if (ISNULL(@sellingpriceEx,0) <> 0 OR ISNULL(@CostPriceEx,0) <> 0)
	begin
		SET @Markup = CASE WHEN ISNULL(@CostPriceEx,0) = 0 THEN @sellingpriceEx ELSE ISNULL(@sellingpriceEx,0) / @CostPriceEx END
	end


--if(@Markup is not null)
--begin
--	set @Markup = convert(varchar(max),convert(decimal(19,2) , @Markup)/100);
--end

if(isnull(@UseLandedCost,0) = 1)
begin
	-- Landed cost Logic
	select top 1 @SQL = [View] from [Views] where class='CV_AccSTOCK_Components'
	SET @SQL = 'SELECT @TotalMaterialCostOUT = SUM(IsNull([Material Cost],0)), @TotalSellingPriceOUT = SUM(IsNull([Selling Price],0)) From (' +  REPLACE(@SQL,'{where}',' WHERE PriStockID = ' + @StockID) + ') As QSV' 
	SET @ParamDefinition = '@TotalMaterialCostOUT money OUTPUT, @TotalSellingPriceOUT money OUTPUT';
	EXECUTE SP_EXECUTESQL @SQL, @ParamDefinition, @TotalMaterialCostOUT=@TotalMaterialCost OUTPUT, @TotalSellingPriceOUT= @TotalSellingPrice OUTPUT;
	SET @CostPriceEx	= @TotalMaterialCost
	SET @sellingpriceEx = @TotalSellingPrice

	/*
	    sSql = gGloop.GetViewString("CV_AccSTOCK_ByProducts")
    sSql = Replace(sSql, "{where}", " WHERE PriStockID = " & Val( _
            mofw.BusinessObject.Recordset!stockId & ""))
    Set LCRec = gGloop.GetDisconnectedRecordset(sSql)

    While Not LCRec.EOF

        TotalCost = TotalCost - LCRec![Material Cost]
        LCRec.MoveNext

    Wend
    Me.txtCostPriceEx.Text = Format(TotalCost, "####0.00000000")
	*/

	select top 1 @SQL = [View] from [Views] where class='CV_AccSTOCK_ByProducts'
	SET @SQL = 'SELECT @TotalMaterialCostOUT = SUM(cast(IsNull([Material Cost],0) as money)) From (' +  REPLACE(@SQL,'{where}',' WHERE PriStockID = ' + @StockID) + ') As QSV' 
	SET @ParamDefinition = '@TotalMaterialCostOUT money OUTPUT';
	EXECUTE SP_EXECUTESQL @SQL, @ParamDefinition, @TotalMaterialCostOUT=@TotalMaterialCost OUTPUT;
	SET @CostPriceEx = @CostPriceEx - @TotalMaterialCost;

	select top 1 @SellingPriceFromComponents =isnull(CustValue,'False') from CRMSetup where [Description] = 'accValid' AND [Variable] = 'SellingPriceFromComponents';

	if(@SellingPriceFromComponents='True')
	begin
		SET @sellingPriceEx = @TotalSellingPrice --Format(TotalSelling, "####0.00000000")
		if(@IsMarginBased = 1) 
			SET @Markup = (1- @CostPriceEx / @TotalSellingPrice) * 100
		else
			SET @Markup = (@TotalSellingPrice / IIf(@CostPriceEx = 0, 1, @CostPriceEx) - 1) * 100		
	end
end
	print 'Cost Price: ' + @CostPriceEx
	--- CalcPrice Logic

	SELECT Top 1 @Ratio = isnull(SoldByToPurchasedByRatio,1) From AccStock where stockid = @StockID
	select @MinSellingPerc = isnull(CustValue,100) from CRMSetup where [Description] = 'GenAccSettings' AND [Variable] = 'MinSellGlobalPerc'

	if(isnull(@IsForexDependant,0)=0)
		set @TotalCost = @CostPriceEx
	else
	begin
		
		 Select top 1 @ForExMultiplier =  Rate from ExchangeRates where exchangeRateID = @ExchangeRateID        
		 set @TotalCost = @ForexBasePrice * @ForExMultiplier
		 set @CostPriceEx = Round(@TotalCost,8)
	end

	set @TotalCost = @TotalCost * ((@CostPriceExBuffer/100)+1)

	if(@IsMarginBased=1) 
	begin
		If @Markup = 100
			set @sellingpriceEx = (@TotalCost * ((@WastePerc /100)+1)) / iif( @Ratio=0,1,@Ratio)			
			--    Me.txtSellingPriceEx.Text = Format((TotalCost) * ((Val(Me.txtWastage.Text & "") / 100) + 1) / IIf(Val(Ratio & "") = 0, 1, Val(Ratio & "")), "###0.00000000")
		Else
			set @sellingpriceEx = (@TotalCost * ((@WastePerc/100)+1) /((100-@Markup)/100)) / iif( @Ratio=0,1,@Ratio)		
			--    Me.txtSellingPriceEx.Text = Format((((TotalCost) * ((Val(Me.txtWastage.Text & "") / 100) + 1) / ((100 - Val(Me.txtMarkup.Text & "")) / 100))) / IIf(Val(Ratio & "") = 0, 1, Val(Ratio & "")), "###0.00000000")    
	end
	else
	begin
		if(@TotalCost != 0)
			set @sellingpriceEx = (@TotalCost * ((@Markup/100)+1) * ((@WastePerc/100)+1)) / IIf(@Ratio =0,1,@Ratio);	
	end

	if(@MinSellingPriceEx = 0)
		set @MinSellingPriceEx = (((@TotalCost) * (((@MinSellingPerc) / 100) + 1))) / IIf(@Ratio = 0, 1, @Ratio);





INSERT INTO accstockprice (
			[StockId] ,[DivisionId],[CostPriceEx]
           ,[SellingPriceEx] ,[MinSellingPriceEx],[CostPriceExBuffer],[RentalPriceEx]
           ,[IsMarginBased],[Markup],[IsForExDependant],[ExchangeRateID]
           ,[ForExMultiplier]
           ,[ForexBasePrice]
           ,[ConvertExchangeRateID]
           ,[ForexDepTotal]
           ,[PriceFromDocTotals]
           ,[CalcPriceUsing]
           ,[CalcPriceUsingPerc]
           ,[UseLandedCost]
           ,[LastUpdated]
           ,[PriceCategoryID]
           ,[ValidFrom]
           ,[ValidTo]
           ,[SupplierID]
           ,[IsContract]
           ,[EntityID]
           ,[SupplierStockCode]
           ,[WastePerc]
           ,[NeverExpire]
           ,[CostLinkedToStockPriceId]
           ,[UseCostPlusMethod]
           ,[NoDiscountAllowed])

		   VALUES (@StockID, @DivisionId, @CostPriceEx,
		   @sellingpriceEx, @MinSellingPriceEx, @CostPriceExBuffer,null,
		   @IsMarginBased, @Markup, @IsForexDependant, @ExchangeRateID,
		   @ForExMultiplier, @ForexBasePrice, @ExchangeRateID, NULL,
		   @PriceFromDocTotals,@CalcPriceUsing,@CalcPriceUsingPerc,
		   @UseLandedCost,CURRENT_TIMESTAMP,@PriceCategoryID,@ValidFromDate,
		   @ValidToDate,@SupplierID,@IsContract,NULL,
		   @Code, @WastePerc, @NeverExpire, NULL,@UseCostPlusMethod,NULL)
		   
		   /*
		   Select top 0 
		   [StockId] ,[DivisionId],[CostPriceEx]
           ,[SellingPriceEx] ,[MinSellingPriceEx],[CostPriceExBuffer],[RentalPriceEx]
           ,[IsMarginBased],[Markup],[IsForExDependant],[ExchangeRateID]
           ,[ForExMultiplier]
           ,[ForexBasePrice]
           ,[ConvertExchangeRateID]
           ,[ForexDepTotal]
           ,[PriceFromDocTotals]
           ,[CalcPriceUsing]
           ,[CalcPriceUsingPerc]
           ,[UseLandedCost]
           ,[LastUpdated]
           ,[PriceCategoryID]
           ,[ValidFrom]
           ,[ValidTo]
           ,[SupplierID]
           ,[IsContract]
           ,[EntityID]
           ,[SupplierStockCode]
           ,[WastePerc]
           ,[NeverExpire]
           ,[CostLinkedToStockPriceId]
           ,[UseCostPlusMethod]
           ,[NoDiscountAllowed]
from AccStockPrice

UNION selECT
		   @StockID, @DivisionId, @CostPriceEx,
		   @sellingpriceEx, @MinSellingPriceEx, @CostPriceExBuffer,null,
		   @IsMarginBased, @Markup, @IsForexDependant, @ExchangeRateID,
		   @ForExMultiplier, @ForexBasePrice, @ExchangeRateID, NULL,
		   @PriceFromDocTotals,@CalcPriceUsing,@CalcPriceUsingPerc,
		   @UseLandedCost,CURRENT_TIMESTAMP,@PriceCategoryID,@ValidFromDate,
		   @ValidToDate,@SupplierID,@IsContract,NULL,
		   @Code, @WastePerc, @NeverExpire, NULL,@UseCostPlusMethod,NULL*/
GO