SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_PROJECTORS_LIST](
@Start AS BIGINT,    
@Length AS BIGINT,    
@RoleID AS INT,    
@UserID AS INT,    
@IsAdmin AS bit,    
@ContainerId AS int,    
@StatusID AS int,    
@LocationID AS int,  
@IsotopeLocationID AS int,
@IsotopeTypeID AS int,
@SourceNo as Nvarchar(max),    
@PigtailNo as Nvarchar(max),    
@LinkedCompany as Nvarchar(max),    
@IsScrollLoad bit    
)    
AS     
--Created by : BHAVESH DABHI    
--Created date : 2021/02/02    
--Modified by : Mubin Saiyed    
--Last modified : 2021/02/22    
--Comments    :     
BEGIN    
    
if @Length = -1 Set @Length = 9223372036854775807     
    
Declare @Count int=0    
Declare @ProjectorList Table    
(    
StockID bigint,    
[RowCount] int,    
ChannelID int,    
StockName varchar(5000),    
LineID bigint,    
LinkedCompany varchar(5000), 
EntityName varchar(5000),  
ProjectName varchar(5000),  
FromContainerID int,    
ToContainerID int,    
ToContainer varchar(5000),    
Additional1 varchar(5000),    
Additional2 varchar(5000),    
Additional3 varchar(5000),    
Additional4 varchar(5000),    
Additional5 int,    
Additional6 int,    
Additional7 varchar(5000),    
Additional8 varchar(5000),    
Additional9 int,    
Additional10 int,    
Additional11 datetime,    
Additional12 datetime,    
SerialNumber varchar(5000),    
TodaysActivity float,    
Status varchar(5000),    
IsShipToCustomer bit,
IsProjectorDetail bit,
Additional9String varchar(5000), 
Additional5String varchar(5000),
ManufacturerName varchar(5000)  
)

Declare @IsClientUser bit=(select top 1 isnull(IsClientUser,'false') from Users where UserID=@UserID)
Declare @DefaultClient int=(select top 1 Default_Customer from Users where UserID=@UserID)
DECLARE @tblEntityIDs TABLE  
(  
 EntityID int  
)
IF @IsClientUser='true'
BEGIN
	Insert into @tblEntityIDs Values(@DefaultClient)
	Insert into @tblEntityIDs
	select ClientID from UserClientMapping where UserID=@UserID
END
    
IF(@ContainerId IS NOT NULL)    
BEGIN    
    
 DECLARE @CalD int = 1    
 DECLARE @Channels int = 0    
 SET @Channels = (select ISNULL(LinkedTo3,0) from LinkLookup where LinkLookupID = @ContainerId)  

 Declare @_Channels TABLE 
 (ID INT)    
     
 WHILE (@Channels >= @CalD)    
 BEGIN    
 Insert Into @_Channels (ID)    
 Values (@CalD)    
 Set @CalD = @CalD + 1    
 END    


 INSERT INTO @ProjectorList(StockID,[RowCount],ChannelID,StockName,LineID,LinkedCompany,EntityName,ProjectName,FromContainerID,ToContainerID,ToContainer,Additional1,Additional2,Additional3,    
 Additional4,Additional5,Additional6,Additional7,Additional8,Additional9,Additional10,Additional11,Additional12,SerialNumber,TodaysActivity,Status,IsShipToCustomer,IsProjectorDetail,Additional9String,Additional5String,ManufacturerName)    
 select s.StockID,0,c.ID, s.StockCode + ' - ' +s.StockDescription as StockName, s.LineID,pp.ProjectName,ee.Company as EntityName,p.ProjectName,s.FromContainerID,s.ToContainerID,(CASE WHEN ll.Comments IS NOT NULL THEN ll.Comments ELSE '' END),s.Additional1,    
 s.Additional2,s.Additional3,s.Additional4,s.Additional5,s.Additional6,s.Additional7,s.Additional8,s.Additional9,s.Additional10,s.Additional11,    
 s.Additional12,s.SerialNo,ISNULL(a.TodaysActivity,0) as TodaysActivity,l.Value,s.IsShipToCustomer,CAST(0 as bit),
 lll.Value as Additional9String,lllll.Value as Additional5String,mf.Company as ManfacturerName
 from @_Channels c    
 LEFT join (select * from AccMANUFACTURE_MATERIALS where Additional1 IS NOT NULL AND ISNULL(InActive,0) != 1 AND (@ContainerId IS NULL OR ToContainerID = @ContainerId)) s on c.ID = CAST(ISNULL(s.Additional1,0) as int)    
 LEFT JOIN V_TodaysActivityCalc a on s.LineID = a.LineID    
 LEFT JOIN Lookup l on s.Additional10 = l.LookupID 
 LEFT JOIN Lookup lll on s.Additional9 = lll.LookupID
 LEFT JOIN Lookup lllll on s.Additional5 = lllll.LookupID
 LEFT JOIN AccStock st on s.StockID = st.StockID  
 LEFT JOIN AccMANUFACTURE am on s.DocID = am.DocID  
 LEFT JOIN Projects pp on am.ProjectID = pp.ProjectID  
 LEFT JOIN LinkLookup ll on s.ToContainerID = ll.LinkLookupID    
 LEFT JOIN Entity e on ll.LocationID = e.EntityID   
 LEFT JOIN Entity ee on s.EntityID = ee.EntityID 
 LEFT JOIN Projects p on s.ProjectID = p.ProjectID
 left join @tblEntityIDs UCM on s.EntityID=UCM.EntityID
 LEFT JOIN Entity mf on s.ManufacturerID = mf.EntityID 
 where (@StatusID IS NULL OR @StatusID = '' OR s.Additional10 = @StatusID)    
 and (@LocationID IS NULL OR @LocationID = '' OR ll.LinkedTo5 = @LocationID)    
 and (@SourceNo IS NULL OR @SourceNo = '' OR s.Additional4 LIKE '%'+@SourceNo+'%')    
 and (@PigtailNo IS NULL OR @PigtailNo = '' OR s.Additional2 LIKE '%'+@PigtailNo+'%')    
 and (@LinkedCompany IS NULL OR @LinkedCompany = '' OR (e.Company+' - ' +e.accountnum) LIKE '%' + @LinkedCompany + '%')    
 and (@IsotopeLocationID IS NULL OR @IsotopeLocationID = '' OR s.Additional9 = @IsotopeLocationID) 
 and (@IsotopeTypeID IS NULL OR @IsotopeTypeID = '' OR st.StockType = @IsotopeTypeID) 
 AND (@IsAdmin=1 OR @IsClientUser!=1 OR (UCM.EntityID is not null))

END    
ELSE     
BEGIN    
 INSERT INTO @ProjectorList(StockID,[RowCount],ChannelID, StockName,LineID,LinkedCompany,EntityName,ProjectName,FromContainerID,ToContainerID,ToContainer,Additional1,Additional2,Additional3,    
 Additional4,Additional5,Additional6,Additional7,Additional8,Additional9,Additional10,Additional11,Additional12,SerialNumber,TodaysActivity,Status,IsShipToCustomer,IsProjectorDetail,Additional9String,Additional5String,ManufacturerName)    
 select s.StockID,0,CAST(s.Additional1 as int) as ChannelID, s.StockCode + ' - ' +s.StockDescription as StockName, s.LineID,e.Company,ee.Company as EntityName,p.ProjectName,s.FromContainerID,s.ToContainerID,(CASE WHEN ll.Comments IS NOT NULL THEN ll.Comments ELSE '' END),s.Additional1,    
 s.Additional2,s.Additional3,s.Additional4,s.Additional5,s.Additional6,s.Additional7,s.Additional8,s.Additional9,s.Additional10,s.Additional11,    
 s.Additional12,s.SerialNo,ISNULL(a.TodaysActivity,0) as TodaysActivity,l.Value,s.IsShipToCustomer ,CAST(0 as bit),
 lll.Value as Additional9String,lllll.Value as Additional5String,mf.Company as ManfacturerName
 from AccMANUFACTURE_MATERIALS s    
 LEFT JOIN V_TodaysActivityCalc a on s.LineID = a.LineID    
 LEFT JOIN Lookup l on s.Additional10 = l.LookupID    
 LEFT JOIN Lookup lll on s.Additional9 = lll.LookupID
 LEFT JOIN Lookup lllll on s.Additional5 = lllll.LookupID
 LEFT JOIN AccStock st on s.StockID = st.StockID    
 LEFT JOIN LinkLookup ll on s.ToContainerID = ll.LinkLookupID    
 LEFT JOIN Entity e on ll.LocationID = e.EntityID    
 LEFT JOIN Entity ee on s.EntityID = ee.EntityID 
 LEFT JOIN Projects p on s.ProjectID = p.ProjectID 
 left join @tblEntityIDs UCM on s.EntityID=UCM.EntityID
 LEFT JOIN Entity mf on s.ManufacturerID = mf.EntityID 
 where    
 s.Additional1 IS NOT NULL
 AND (@ContainerId IS NULL OR s.ToContainerID = @ContainerId)    
 and (@StatusID IS NULL OR @StatusID = '' OR s.Additional10 = @StatusID)    
 and (@LocationID IS NULL OR @LocationID = '' OR ll.LinkedTo5 = @LocationID)    
 and (@SourceNo IS NULL OR @SourceNo = '' OR s.Additional4 LIKE '%'+@SourceNo+'%')    
 and (@PigtailNo IS NULL OR @PigtailNo = '' OR s.Additional2 LIKE '%'+@PigtailNo+'%')    
 and (@LinkedCompany IS NULL OR @LinkedCompany = '' OR (e.Company+' - ' +e.accountnum) LIKE '%' + @LinkedCompany + '%')    
 and (@IsotopeLocationID IS NULL OR @IsotopeLocationID = '' OR s.Additional9 = @IsotopeLocationID) 
 and (@IsotopeTypeID IS NULL OR @IsotopeTypeID = '' OR st.StockType = @IsotopeTypeID) 
 AND (@IsAdmin=1 OR @IsClientUser!=1 OR (UCM.EntityID is not null))
END   

DECLARE @IsProData as bit = 0

IF((select COUNT(*) from @ProjectorList where StockID IS NOT NULL) > 0)
BEGIN  
	set @IsProData = CAST(1 as bit)  
END
ELSE
BEGIN
	set @IsProData = CAST(0 as bit) 
END
    
set @Count = (select COUNT(LineID) from @ProjectorList)    
    
update @ProjectorList    
set [RowCount] = @Count,IsProjectorDetail = @IsProData   
    
    
select * from @ProjectorList q    
order by CAST(q.ChannelID as int)    
OFFSET @Start ROWS       -- skip 10 rows    
FETCH NEXT @Length ROWS ONLY    
    
    
Declare @StatusViewColumn Table    
(    
StatusID int,    
Color nvarchar(max),    
Position int    
)    
    
IF(@IsScrollLoad = 0)    
BEGIN    
 insert into @StatusViewColumn    
 select StatusID,StatusColor,Position from StatusViewColumn    
 where UserID=@UserID and ClassType='TransferStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0    
     
 Declare @UserCount int=0    
 set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)    
 if @UserCount = 0    
 BEGIN    
 insert into @StatusViewColumn    
 select StatusID,StatusColor,Position from StatusViewColumn    
 where RoleID=@RoleID and ClassType='TransferStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0    
 END    
     
 select SL.StatusID,    
 UPPER(SL.Status) as Status,ISNULL(SLCOUNT.Count, 0) as Count,    
 REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from     
 (select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='TransferStatus') SL    
 JOIN @StatusViewColumn SVC    
 ON SL.StatusID = SVC.StatusID    
 lEFT JOIN     
 (select p.Additional10,    
 COUNT(*) as Count from @ProjectorList p group by p.Additional10) SLCOUNT    
 ON SL.StatusID=SLCOUNT.Additional10    
 order by SVC.Position    
END    
ELSE    
BEGIN    
 select * from @StatusViewColumn    
END    
    
END
GO