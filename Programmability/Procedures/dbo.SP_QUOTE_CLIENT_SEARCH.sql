SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_QUOTE_CLIENT_SEARCH]
@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@ClientName Nvarchar(max),
@DisplayInactive as bit,
@IsAdmin BIT,
@UserID INT
AS
--Created by : BHAVESH DABHI
--Created date : 2021/02/22	
--Modified by : BHAVESH DABHI
--Last modified : 2021/03/31	
--Comments    : Combined the filters

if @Length = -1 Set @Length = 9223372036854775807 
Declare @Count int=0

Declare @DivEntityIDs Table
(
  EntityID int
)

IF(ISNULL(@IsAdmin,0) = 0)
BEGIN
	Insert into @DivEntityIDs
    select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID
	where ud.UserID = @UserID
END


Declare @ClientList Table
(
EntityID int,
[RowCount] int,
ClientName varchar(5000),
AccountNumber varchar(5000),
MobileNo varchar(5000),
TelephoneNo varchar(5000),
Address nvarchar(max)
)

INSERT INTO @ClientList
SELECT 
	e.EntityID, 
	0,
	e.Company as ClientName, 
	e.accountnum as AccountNumber, 
	e.Switchboard as MobileNo,
	e.comptel as TelephoneNo,
	(select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')
+' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')+' '+ISNULL(Address4,'')
from EntityAddress 
where EntityID=e.EntityID
and (AddressType='Delivery' OR IsDefault = 1 OR AddressType = AddressType)) as Address
FROM Entity e
WHERE 
e.Company is not null
AND e.InActive = (CASE WHEN @DisplayInactive = 1 THEN e.InActive ELSE 0 END)
AND (@IsAdmin = 1 OR e.EntityID IN (select * from @DivEntityIDs))
AND (@ClientName IS NULL OR e.Company LIKE '%'+@ClientName+'%' OR e.accountnum LIKE '%'+@ClientName+'%' OR e.Switchboard LIKE '%'+@ClientName+'%' OR e.comptel LIKE '%'+@ClientName+'%')


set @Count = (select COUNT(EntityID) from @ClientList)

update @ClientList
set [RowCount] = @Count



select * from @ClientList q
order by
CASE WHEN @SortBy = 0 AND @SortOrder is null
THEN EntityID END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'
THEN ClientName END ASC,
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'
THEN ClientName END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'
THEN AccountNumber END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN AccountNumber END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN MobileNo END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN MobileNo END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN TelephoneNo END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN TelephoneNo END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'
THEN Address END ASC,
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'
THEN Address END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
GO