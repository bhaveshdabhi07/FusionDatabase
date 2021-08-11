SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_BAGGAGE_LIST]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@IDNumber varchar(max),
	@Passenger varchar(max),
	@CreatedDateFrom datetime,
	@CreateDateTo datetime,
	@CreatedBys varchar(max)
)
AS
BEGIN
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2019/06/24
Last modified by  :    
Last modified     :    
***************************************************************************/
Declare @RowCount int

SELECT * INTO #TEMP
FROM
(
	select 
	 Null RowNumber,
	 NULL [RowCount],
	 bm.BaggageCostID,
	 tp.bookingID,
	 tp.IDNumber,
	 tp.CellNr,
	RTRIM(LTRIM(isnull(tp.FirstName,'')+' '+isnull(tp.Surname,''))) Passenger,
	CONVERT(DATETIME, CONVERT(CHAR(8), bm.DateCreated, 112) + ' ' + CONVERT(CHAR(8), bm.TimeCreated, 108)) CreatedDateTime,
	RTRIM(LTRIM(isnull(usr.FirstName,'')+' '+isnull(usr.Surname,''))) CreatedBy,
	Cast(Sum(ISNULL(bd.StockQTY,0)) as decimal(18,2)) TotalPieces,
	Cast(Sum((ISNULL(bd.StockPrice,0) * ISNULL(bd.StockQTY,0)) * (IIF(bd.Tax <> null,1,(1+(bd.Tax/100))))) as decimal(18,2)) TotalCost
	from BusMan_BaggageCostsMaster bm
	left join BusMan_BaggageCostsDetails bd on bm.BaggageCostID=bd.BaggageCostID
	left join TripPassengers tp on bm.PassengerID=tp.PassengerID 
	left join Users usr on bm.CreatedBY = usr.UserID
WHERE (@IDNumber IS NULL OR isnull(tp.IDNumber,'') like  '%' +isnull(@IDNumber,'')  + '%')
AND (@Passenger IS NULL OR isnull(RTRIM(LTRIM(isnull(tp.FirstName,'')+' '+isnull(tp.Surname,''))),'') like  '%' +isnull(@Passenger,'')  + '%')
and (@CreatedDateFrom is null or @CreatedDateFrom = '' OR CAST(CONVERT(DATETIME, CONVERT(CHAR(8), bm.DateCreated, 112) + ' ' + CONVERT(CHAR(8), bm.TimeCreated, 108)) as Date) >= CAST(@CreatedDateFrom as Date))
and (@CreateDateTo is null or @CreateDateTo = '' OR CAST(CONVERT(DATETIME, CONVERT(CHAR(8), bm.DateCreated, 112) + ' ' + CONVERT(CHAR(8), bm.TimeCreated, 108)) as Date) <= CAST(@CreateDateTo as Date))
and (@CreatedBys is null or @CreatedBys = '' OR CharIndex(',' + convert(varchar,bm.CreatedBY) +',' ,  ',' + @CreatedBys + ',') > 0)
Group by bm.BaggageCostID,tp.bookingID,tp.IDNumber,tp.CellNr,bm.DateCreated,bm.TimeCreated,usr.FirstName,usr.Surname,
tp.FirstName,tp.Surname
) A


SET @RowCount = (SELECT count(*) FROM #TEMP)

UPDATE #Temp Set [RowCount] = @RowCount

DECLARE @DynamicSQL AS NVARCHAR (1000)
DECLARE @Colname AS VARCHAR(100)

SET @Colname =
CASE ISNULL(@SortBy,0)
                     WHEN 1 THEN 'bookingID'
                     WHEN 2 THEN 'IDNumber'
                     WHEN 3 THEN 'CellNr'
                     WHEN 4 THEN 'Passenger'
                     WHEN 5 THEN 'CreatedDateTime'
                     WHEN 6 THEN 'CreatedBy'
					 WHEN 7 THEN 'TotalPieces'
					 WHEN 8 THEN 'TotalCost'
                     WHEN 0 THEN 'BaggageCostID' END

SET @DynamicSQL = 'UPDATE #TEMP SET [RowNumber] = R FROM(SELECT BaggageCostID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortOrder,'desc') + ') AS R FROM #TEMP) AS A WHERE A.BaggageCostID = #TEMP.BaggageCostID'

EXEC sp_executesql @DynamicSQL

SELECT * FROM #Temp
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))
ORDER BY [RowNumber]

Drop Table #TEMP

END
GO