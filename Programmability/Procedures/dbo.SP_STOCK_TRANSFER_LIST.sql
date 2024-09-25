SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_STOCK_TRANSFER_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@IsAdmin AS bit,
@IsClientUser AS bit,
@ClientID AS int,
@DateFrom as datetime,
@DateTo as datetime,
@DocNoCodeDesc as varchar(max),
@StockCode as varchar(max),
@StocDescription as varchar(max),
@StockComments as varchar(max),
@ContainerList as varchar(max),
@CreatedList as varchar(max),
@DivisionList as varchar(max),
@StockDocStatus as varchar(max),
@CompanyName as varchar(500),
@ShowCompleted AS bit
)
AS 
/***************************************************************************

Created by        :     

Created date      :     

Last modified by  :     Himanshu Sharma

Last modified     :     2024/09/25

Comments		  :     Added CreatedByPicture and ReceivedByPicture

***************************************************************************/
Begin
SELECT  *
FROM  (select ROW_NUMBER() OVER (order by DocID) AS 'RowNumber',Count(*) Over() as 'RowCount',DocID,DocNo,
CreatedBy,DateCreated,DateCompleted,DocType,DocStatus,PreviousDocID,ClientID,CostPriceEx,FromContainerID,
ToContainerID,CreatedName,AuthorisedName,DivisionID,DivisionName,ClientName,FromContainerName,ToContainerName,
Qty,ProcessedBy as ReceivedBy,StockCode,StockDescription,ClientPO as Reference,Memo as Comments,
Comments as CompletionsComments,SCP.StaffPicture as CreatedByPicture,SRP.StaffPicture as ReceivedByPicture
FROM V_STOCK_TRANSFERLIST
LEFT JOIN (SELECT ss.StaffPicture, u.UserID FROM Staff ss join Users u on ss.StaffID = u.StaffID) AS SCP
      ON SCP.UserID = CreatedBy
LEFT JOIN (SELECT ss.StaffPicture, u.UserID FROM Staff ss join Users u on ss.StaffID = u.StaffID) AS SRP
      ON SRP.UserID = ProcessedBy
where (@DateFrom IS NULL OR DateCreated >= @DateFrom)
and (@DateTo IS NULL OR DateCreated < @DateTo)
and ((@DocNoCodeDesc IS NULL OR StockCode like '%'+ @DocNoCodeDesc + '%') or
(@DocNoCodeDesc IS NULL OR StockDescription like '%'+ @DocNoCodeDesc + '%') or
(@DocNoCodeDesc IS NULL OR Cast(DocNo as nvarchar(max)) like '%'+ @DocNoCodeDesc + '%'))
and (@StockCode IS NULL OR StockCode like '%'+ @StockCode + '%')
and (@StocDescription IS NULL OR StockDescription like '%'+ @StocDescription + '%')
and (@StockComments IS NULL OR Memo like '%'+ @StockComments + '%')
and ((@ContainerList is null or @ContainerList = '' OR CharIndex(',' + convert(varchar,FromContainerID ) +',' ,  ',' + @ContainerList + ',') > 0) or
(@ContainerList is null or @ContainerList = '' OR CharIndex(',' + convert(varchar,ToContainerID ) +',' ,  ',' + @ContainerList + ',') > 0))
and (@CreatedList is null or @CreatedList = '' OR CharIndex(',' + convert(varchar,CreatedBy ) +',' ,  ',' + @CreatedList + ',') > 0)
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,DivisionID ) +',' ,  ',' + @DivisionList + ',') > 0)
and (@StockDocStatus is null or @StockDocStatus = '' OR CharIndex(',' + convert(varchar,DocStatus ) +',' ,  ',' + @StockDocStatus + ',') > 0)

and ((@ShowCompleted = 1 AND DocStatus LIKE '%complete%') OR (@ShowCompleted = 0 AND DocStatus NOT LIKE '%complete%'))

and ((@IsAdmin = 0
and ((@IsClientUser=0 and ProcessedBy = @UserID)
or(@IsClientUser= 1 and ClientID = @ClientID)))
or @IsAdmin =1)
and(@CompanyName is null or ClientName like '%'+@CompanyName + '%')
) A
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1)
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN DocNo END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN DocNo END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN CreatedBy END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN CreatedBy END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN DivisionName END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN DivisionName END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN FromContainerName END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN FromContainerName END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN ToContainerName END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN ToContainerName END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
            THEN DateCreated END ASC,
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
            THEN DateCreated END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
            THEN Qty END ASC,
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
            THEN Qty END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
            THEN DocStatus END ASC,
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
            THEN DocStatus END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
            THEN AuthorisedName END ASC,
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
            THEN AuthorisedName END DESC,
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
            THEN StockCode END ASC,
      CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
            THEN StockCode END DESC,
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
            THEN StockDescription END ASC,
      CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
            THEN StockDescription END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'
            THEN Reference END ASC,
      CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'
            THEN Reference END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'
            THEN Comments END ASC,
      CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'
            THEN Comments END DESC,
CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'
            THEN Comments END ASC,
      CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'
            THEN Comments END DESC,
CASE WHEN @SortBy = 0  
            THEN DocID END DESC

Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='StockDocStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='StockDocStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
END

select SL.LookupID as StatusID,CAST(ISNULL(SLCOUNT.Value,0)as decimal(18,2)) as Value,SL.Value as Status,
ISNULL(SLCOUNT.Count, 0) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from Lookup SL
JOIN @StatusViewColumn SVC
ON SL.LookupID = SVC.StatusID
lEFT JOIN (
Select Count(DocID) as Count,
SUM(Qty) as Value,
DocStatus as Status 
FROM V_STOCK_TRANSFERLIST
where (@DateFrom IS NULL OR DateCreated >= @DateFrom)
and (@DateTo IS NULL OR DateCreated < @DateTo)
and ((@DocNoCodeDesc IS NULL OR StockCode like '%'+ @DocNoCodeDesc + '%') or
(@DocNoCodeDesc IS NULL OR StockDescription like '%'+ @DocNoCodeDesc + '%') or
(@DocNoCodeDesc IS NULL OR Cast(DocNo as nvarchar(max)) like '%'+ @DocNoCodeDesc + '%'))
and (@StockCode IS NULL OR StockCode like '%'+ @StockCode + '%')
and (@StocDescription IS NULL OR StockDescription like '%'+ @StocDescription + '%')
and (@StockComments IS NULL OR Memo like '%'+ @StockComments + '%')
and ((@ContainerList is null or @ContainerList = '' OR CharIndex(',' + convert(varchar,FromContainerID ) +',' ,  ',' + @ContainerList + ',') > 0) or
(@ContainerList is null or @ContainerList = '' OR CharIndex(',' + convert(varchar,ToContainerID ) +',' ,  ',' + @ContainerList + ',') > 0))
and (@CreatedList is null or @CreatedList = '' OR CharIndex(',' + convert(varchar,CreatedBy ) +',' ,  ',' + @CreatedList + ',') > 0)
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,DivisionID ) +',' ,  ',' + @DivisionList + ',') > 0)
and (@StockDocStatus is null or @StockDocStatus = '' OR CharIndex(',' + convert(varchar,DocStatus ) +',' ,  ',' + @StockDocStatus + ',') > 0)

and ((@ShowCompleted = 1 AND DocStatus LIKE '%complete%') OR (@ShowCompleted = 0 AND DocStatus NOT LIKE '%complete%'))

and ((@IsAdmin = 0
and ((@IsClientUser=0 and ProcessedBy = @UserID)
or(@IsClientUser= 1 and ClientID = @ClientID)))
or @IsAdmin =1)
and(@CompanyName is null or ClientName like '%'+@CompanyName + '%')
Group by DocStatus
) SLCOUNT
ON SL.Value=SLCOUNT.Status
where SL.Class='StockDocStatus'
END
GO