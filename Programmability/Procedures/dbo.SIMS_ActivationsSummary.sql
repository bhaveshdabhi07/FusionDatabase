SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SIMS_ActivationsSummary]
@Start BIGINT = null,
@Length BIGINT = null,
@SortColumn AS INT = null,
@SortDir AS NVARCHAR(10) = null,
@ProductType AS varchar(max) = null,
@Year AS Int = null,
@Month AS Int = null,
@Dealer AS varchar(max) = null,
@SubDealer AS varchar(max) = null,
@Ids AS nvarchar(max) = null,
@IsClient bit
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

if @Length = -1 Set @Length = 9223372036854775807 
DECLARE @DealerPercTbl TABLE (Perc INT)
Declare @Count int=0

Declare @ActivationList Table
(
SIMS_ActivationsID int,
COMM_EXCL float,
DealerID int,
SubDealerID int,
Dealer varchar(max),
SubDealer varchar(max),
DealerPerc decimal
)

Declare @ActivationSummary Table
(
[Key] varchar(max),
ROW_COUNT int,
TotalComm float,
EntityID int,
HoldingCompanyID int,
Dealer varchar(max),
SubDealer varchar(max),
NrOfActivations int
)

INSERT INTO @ActivationList(SIMS_ActivationsID,COMM_EXCL,DealerID,SubDealerID,Dealer,SubDealer,DealerPerc)

select cast(s.SIMS_ActivationsID as int) as SIMS_ActivationsID,
s.COMM_EXCL,
ssd.EntityID,
ssd.SubDealerID,
e.Company as Dealer,
hc.Company as SubDealer,
s.DealerPerc
FROM SIMS_Activations s
join SIMS_STOCK ssd on ISNULL(s.SIM,0) = ISNULL(ssd.SimNo,0) AND ISNULL(s.BOX_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBoxNo,0) AND ISNULL(s.BRICK_SERIAL_NUMBER,0) = ISNULL(ssd.SimKitBrickNo,0)
join Entity e on ssd.EntityID = e.EntityID
Left join Entity hc on ssd.SubDealerID = hc.EntityID

WHERE 
(@Dealer IS NULL OR e.Company like '%' + @Dealer + '%' ) AND
(@SubDealer IS NULL OR hc.Company like '%' + @SubDealer + '%' ) AND
(@Year IS NULL OR Year(s.ACTIVATION_DATE) = @Year) AND
(@Month IS NULL OR Month(s.ACTIVATION_DATE) = @Month)


UNION ALL

SELECT cast(s.SIMS_ActivationsID as int) as SIMS_ActivationsID,
s.COMM_EXCL,
ss.EntityID,
ss.SubDealerID,
 'Not Activated' AS Dealer,
 null as SubDealer,
 s.DealerPerc
from SIMS_Activations s
LEFT JOIN SIMS_STOCK ss ON ISNULL(s.SIM,0) = ISNULL(ss.SimNo,0) AND ISNULL(s.BOX_SERIAL_NUMBER,0) = ISNULL(ss.SimKitBoxNo,0) AND ISNULL(s.BRICK_SERIAL_NUMBER,0) = ISNULL(ss.SimKitBrickNo,0)
where (ss.SIMSStockID is null OR ss.EntityID is null) AND
(@Dealer IS NULL OR 'Not Activated' like '%' + @Dealer + '%' ) AND
(@Year IS NULL OR Year(s.ACTIVATION_DATE) = @Year) AND
(@Month IS NULL OR Month(s.ACTIVATION_DATE) = @Month)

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

END

Insert into @ActivationSummary([Key],TotalComm,ROW_COUNT,EntityID,Dealer,HoldingCompanyID,SubDealer,NrOfActivations)
select '#'+ convert(varchar(50),ISNULL(DealerID,0)) + convert(varchar(50),ISNULL(SubDealerID,'')) as [Key], SUM(COMM_EXCL) as TotalComm,0, DealerID as EntityID,Dealer as Dealer,SubDealerID as HoldingCompanyID, ISNULL(SubDealer,'') as SubDealer,COUNT(1) AS NrOfActivations from @ActivationList 
GROUP BY DealerID,SubDealerID,Dealer,SubDealer

set @Count = (select COUNT(*) from @ActivationSummary)
update @ActivationSummary
set ROW_COUNT = @Count

select * from @ActivationSummary q WHERE
(@Ids is null OR CharIndex(',' + convert(varchar, q.[Key]) +',' ,  ',' + @Ids + ',') > 0)
order by q.NrOfActivations desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY


SELECT Cast(count(1) as float) as [Activation]
,Cast(SUM(s.TotalComm) as float) AS [Com]
FROM @ActivationSummary s

SELECT COUNT(DISTINCT s.Dealer) as Dealers
FROM @ActivationSummary s

SELECT COUNT(DISTINCT s.SubDealer) as SubDealers
FROM @ActivationSummary s

END
GO