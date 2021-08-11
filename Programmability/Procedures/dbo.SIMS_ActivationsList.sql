SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SIMS_ActivationsList]
@Start BIGINT = null,
@Length BIGINT = null,
@ProductType AS varchar(max) = null,
@Year AS Int = null,
@Month AS Int = null,
@Dealer AS varchar(max) = null,
@SubDealer AS varchar(max) = null,
@Ids AS nvarchar(max) = null,
@IsClient bit,
@HoldingID int = null,
@SubDealerID int = null
AS
BEGIN
-- =============================================
-- Author:	Shimyon Parmar
-- Create date: 2019-02-27
-- Description:	List of SIMS_Activations Entry
-- Last modified by :	Bhavesh Dabhi
-- Last modified: 2019-08-09
-- Description:	added the dealer perc filter
-- =============================================
SET NOCOUNT ON;

DECLARE @DealerPercTbl TABLE (Perc INT)
Declare @Count int=0

Declare @ActivationList Table
(
SIMS_ActivationsID int,
ROW_COUNT int,
PROVINCE varchar(max),
REGION_NAME varchar(max),
ProductSubType varchar(max),
ProductType varchar(max),
DISTRIBUTION_DATE datetime,
MSISDN varchar(max),
SIM varchar(max),
SERIAL_NUMBER varchar(max),
TRX_NUMBER float,
BOX_SERIAL_NUMBER varchar(max),
BRICK_SERIAL_NUMBER varchar(max),
ACTIVATION_DATE datetime,
COMM_MTH varchar(max),
COMM_EXCL float,
VAT float,
COMM_INCL float,
Dealer varchar(max),
SubDealer varchar(max),
DealerPerc decimal
)

INSERT INTO @ActivationList(SIMS_ActivationsID,ROW_COUNT,PROVINCE,REGION_NAME,ProductSubType,ProductType,DISTRIBUTION_DATE,
MSISDN,SIM,SERIAL_NUMBER,TRX_NUMBER,BOX_SERIAL_NUMBER,BRICK_SERIAL_NUMBER,ACTIVATION_DATE,COMM_MTH,COMM_EXCL,VAT,COMM_INCL,Dealer,SubDealer,DealerPerc)

select cast(s.SIMS_ActivationsID as int) as SIMS_ActivationsID,
0,
s.PROVINCE,
s.REGION_NAME,
s.ProductSubType,
s.ProductType,
s.DISTRIBUTION_DATE,
s.MSISDN,
s.SIM,
s.SERIAL_NUMBER,
s.TRX_NUMBER,
s.BOX_SERIAL_NUMBER,
s.BRICK_SERIAL_NUMBER,
s.ACTIVATION_DATE,
s.COMM_MTH,
s.COMM_EXCL,
s.VAT,
s.COMM_INCL,
e.Company as Dealer,
hc.Company as SubDealer,
s.DealerPerc
FROM SIMS_Activations s
left join SIMS_STOCK ssd on ISNULL(s.SIM,0) = ISNULL(ssd.SimNo,0) AND ISNULL(s.BOX_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBoxNo,0) AND ISNULL(s.BRICK_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBrickNo,0)
left join Entity e on ssd.EntityID = e.EntityID
Left join Entity hc on ssd.SubDealerID = hc.EntityID

WHERE 
((@HoldingID IS NULL AND (E.EntityID is null OR ssd.SIMSStockID is null)) OR 
(@HoldingID IS NOT NULL AND E.EntityID = @HoldingID AND ((@SubDealerID IS NOT NULL AND ssd.SubDealerID = @SubDealerID) OR (@SubDealerID IS NULL AND ssd.SubDealerID is null)))) AND
(@Dealer IS NULL OR e.Company like '%' + @Dealer + '%' ) AND
(@SubDealer IS NULL OR hc.Company like '%' + @SubDealer + '%' ) AND
(@Year IS NULL OR Year(s.ACTIVATION_DATE) = @Year) AND
(@Month IS NULL OR Month(s.ACTIVATION_DATE) = @Month) AND
(@Ids is null OR CharIndex(',' + convert(varchar, s.SIMS_ActivationsID) +',' ,  ',' + @Ids + ',') > 0)

set @Count = (select COUNT(SIMS_ActivationsID) from @ActivationList)
update @ActivationList
set ROW_COUNT = @Count


IF(@IsClient = 1)
BEGIN
	insert into @DealerPercTbl(Perc)
	select DISTINCT DealerPerc from @ActivationList where DealerPerc is not null

	SET NOCOUNT ON
	DECLARE @DealerPerc decimal
	
	DECLARE bulk_entry CURSOR STATIC FOR 
	SELECT Perc from @DealerPercTbl 
	OPEN bulk_entry
	IF @@CURSOR_ROWS > 0
	BEGIN 
		FETCH NEXT FROM bulk_entry INTO @DealerPerc
		WHILE @@Fetch_status = 0
		BEGIN
			Declare @LastRowNo int
			set @LastRowNo = (select top 1 SIMS_ActivationsID from (select TOP (@DealerPerc) percent 
			 SIMS_ActivationsID from @ActivationList where DealerPerc = @DealerPerc order by SIMS_ActivationsID) ass
			 order by SIMS_ActivationsID desc)

			 delete from @ActivationList where SIMS_ActivationsID > @LastRowNo AND DealerPerc = @DealerPerc
	
			FETCH NEXT FROM bulk_entry INTO @DealerPerc
		END
	END
	CLOSE bulk_entry
	DEALLOCATE bulk_entry
	SET NOCOUNT OFF 

	set @Count = (select COUNT(SIMS_ActivationsID) from @ActivationList)
	update @ActivationList
	set ROW_COUNT = @Count
END

select * from @ActivationList q
order by q.SIMS_ActivationsID
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO