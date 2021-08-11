CREATE TABLE [dbo].[MachineDetails] (
  [MachineConfigID] [int] IDENTITY,
  [ModelTypeID] [bigint] NULL,
  [Options] [varchar](50) NULL,
  [InterfaceScale] [varchar](50) NULL,
  [FolderTypeID] [bigint] NULL,
  [FeederType] [bigint] NULL,
  [LabelTypeID] [bigint] NULL,
  [LetteroppenerID] [bigint] NULL,
  [InkCatridgeID] [bigint] NULL,
  [IObase] [bit] NULL,
  [Tarrifs] [bit] NULL,
  [Statsonline] [bit] NULL,
  [Statsoffline] [bit] NULL,
  [Framalink] [varchar](500) NULL,
  [Serialno] [varchar](50) NULL,
  [Licenceno] [varchar](50) NULL,
  [CDNo] [varchar](50) NULL,
  [CostCentre] [varchar](50) NULL,
  [Valuesettings] [varchar](50) NULL,
  [TownDie] [varchar](50) NULL,
  [Contractrenewaldate] [datetime] NULL,
  [Instalationdate] [datetime] NULL,
  [Guaranteedate] [datetime] NULL,
  [RMSDate] [datetime] NULL,
  [EntityID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [Creaetedby] [int] NULL,
  [ModifyDate] [datetime] NULL,
  [Modifiedby] [int] NULL,
  [EntityContactID] [bigint] NULL,
  [StatusID] [int] NULL,
  [Notes] [varchar](8000) NULL,
  [StockID] [int] NULL,
  [emailSent] [bit] NULL,
  [FolderStockID] [int] NULL,
  [MachineNumber] [varchar](50) NULL,
  [MachineDescription] [varchar](100) NULL,
  [MasterMachineID] [int] NULL,
  [IsActive] [bit] NULL,
  [DivisionID] [int] NULL,
  [datecaptured] [datetime] NULL,
  [Exptwo] [datetime] NULL,
  [Expthree] [datetime] NULL,
  [CashPrice] [float] NULL,
  [CurrentRental] [float] NULL,
  [Settlement] [float] NULL,
  [CurrentPeriodID] [int] NULL,
  [EscalationID] [int] NULL,
  [Residual] [int] NULL,
  [ContractP] [int] NULL,
  [CurrentPer] [int] NULL,
  [TimeLeftID] [int] NULL,
  [Replaced] [varchar](100) NULL,
  [TotalOveralCost] [float] NULL,
  [AnnualEscalationID] [int] NULL,
  [timeCon] [float] NULL,
  [Timeleft] [float] NULL,
  [CurrentTime] [float] NULL,
  [OwnershipID] [int] NULL,
  [rentalno] [float] NULL,
  [CurrentPeriod] [int] NULL,
  [MachineMakeID] [int] NULL,
  [Billable] [bit] NULL,
  [SupplierID] [int] NULL,
  [SupplierInvoiceNo] [int] NULL,
  [ContractNo] [bigint] NULL,
  [Serialnumbers] [varchar](50) NULL,
  [HoldingCompanyID] [int] NULL,
  [clourQty] [int] NULL,
  [blackbillimg] [int] NULL,
  [colourbilling] [int] NULL,
  [Sdate] [datetime] NULL,
  [Edate] [datetime] NULL,
  [EscalationMonth] [datetime] NULL,
  [QTY] [int] NULL,
  [copychangecolour] [float] NULL,
  [CurrentCopyChange] [float] NULL,
  [AverageMonthlyCost] [float] NULL,
  [MonthlyCostColour] [float] NULL,
  [copychargeblack] [float] NULL,
  [CurrentCopyBlackCharge] [float] NULL,
  [AverageMonthly] [float] NULL,
  [BlackMonthly] [float] NULL,
  [TotalCostBlack] [float] NULL,
  [BPriceCategoryID] [int] NULL,
  [BStockID] [int] NULL,
  [CPriceCategoryID] [int] NULL,
  [CStockID] [int] NULL,
  [IPAddress] [varchar](100) NULL,
  [Other1] [nvarchar](max) NULL,
  [Other2] [nvarchar](max) NULL,
  [Other3] [nvarchar](max) NULL,
  [Other4] [nvarchar](max) NULL,
  [Other5] [nvarchar](max) NULL,
  [Other6] [nvarchar](max) NULL,
  [Other7] [nvarchar](max) NULL,
  [Other8] [nvarchar](max) NULL,
  [BranchName] [nvarchar](max) NULL,
  [URL] [nvarchar](max) NULL,
  [StaffMemberID] [int] NULL,
  [ProjectID] [int] NULL,
  CONSTRAINT [PK_MachineDetails] PRIMARY KEY CLUSTERED ([MachineConfigID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE TRIGGER [Machine_AuditLog] ON [dbo].[MachineDetails] FOR UPDATE, DELETE
AS
 
DECLARE @bit INT ,
 @FIELD INT ,
 @maxfield INT ,
 @CHAR INT ,
 @fieldname nvarchar(max) ,
 @fieldType nvarchar(max) ,
 @Id nvarchar(max) ,
 @Operation nvarchar(max) ,
 @TableName nvarchar(max) ,
 @OldValue nvarchar(max) ,
 @NewValue nvarchar(max) ,
 @TableId nvarchar(max) ,
 @UpdatedBy nvarchar(max),
 @UpdateDate nvarchar(max),
 @SQL nvarchar(max), 
 @PKCols nvarchar(max) ,
 @TYPE nvarchar(50) ,
 @PKSelect nvarchar(max)
 
 SELECT @TableName = 'MachineDetails'
 
 -- date and user
 SELECT  @UpdateDate = CONVERT(nvarchar(20), getdate(), 20)
 --OR USE CONVERT(nvarchar(23), getdate(), 121) 

 -- Action
 IF EXISTS (SELECT * FROM inserted)
  IF EXISTS (SELECT * FROM deleted)
   SELECT @TYPE = 'Update'
  ELSE
   SELECT @TYPE = 'Insert'
 ELSE
     SELECT @TYPE = 'Delete'
 
-- Print @TYPE
 -- get list of columns
 SELECT * INTO #ins FROM inserted
 SELECT * INTO #del FROM deleted
 
 -- Get primary key columns for full outer join (Employee id)
 SELECT @PKCols = COALESCE(@PKCols + ' and', ' on') + ' i.' + c.COLUMN_NAME + ' = d.' + c.COLUMN_NAME
 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS pk ,
  INFORMATION_SCHEMA.KEY_COLUMN_USAGE c
 WHERE  pk.TABLE_NAME = @TableName
 AND CONSTRAINT_TYPE = 'PRIMARY KEY'
 AND c.TABLE_NAME = pk.TABLE_NAME
 AND c.CONSTRAINT_NAME = pk.CONSTRAINT_NAME
 
 
 -- Get primary key select for insert (table id)
 SELECT  @PKSelect = COALESCE(@PKSelect+'+','') + 'convert(nvarchar(max),coalesce(i.' + COLUMN_NAME +',d.' + COLUMN_NAME + '))'
 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS pk ,
  INFORMATION_SCHEMA.KEY_COLUMN_USAGE c
 WHERE  pk.TABLE_NAME = @TableName
 AND CONSTRAINT_TYPE = 'PRIMARY KEY'
 AND c.TABLE_NAME = pk.TABLE_NAME
 AND c.CONSTRAINT_NAME = pk.CONSTRAINT_NAME



 SELECT @FIELD = 0, @maxfield = MAX(ORDINAL_POSITION) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = @TableName
 
 while @FIELD < @maxfield
 BEGIN
  SELECT @FIELD = MIN(ORDINAL_POSITION) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = @TableName AND ORDINAL_POSITION > @FIELD
  SELECT @bit = (@FIELD - 1 )% 8 + 1
  SELECT @bit = POWER(2,@bit - 1)
  SELECT @CHAR = ((@FIELD - 1) / 8) + 1
     
  SELECT @fieldname = COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = @TableName AND ORDINAL_POSITION = @FIELD 
   SELECT @fieldType = DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = @TableName AND ORDINAL_POSITION = @FIELD 
 
  IF(NOT (@fieldname ='CreatedDate')and NOT(@fieldname ='Creaetedby')and NOT(@fieldname ='ModifyDate')and NOT(@fieldname ='Modifiedby'))
 BEGIN
	SELECT @SQL =   'insert into GlobAuditLog (Operation,Module, TableName, TableID, FieldName, OldValue,NewValue,UpdatedBy, UpdatedDate,ReferenceID)  ' 
    SELECT @SQL = @SQL +  ' select ''' + @TYPE + ''''
	SELECT @SQL = @SQL +  ',''Machine'''
    SELECT @SQL = @SQL +  ',''' + @TableName + ''''
    SELECT @SQL = @SQL +  ',convert(nvarchar(max),' + @PKSelect + ')' 
    SELECT @SQL = @SQL +  ',''' + (CASE WHEN @fieldname='IsActive' thEN 'Active'
									WHEN @fieldname='DivisionID' THEN 'Division'
									when @fieldname='EntityContactID' THEN 'Contact'
									when @fieldname='EntityID' THEN 'Company'								
									when @fieldname='StockID' THEN 'Item'
									when @fieldname='MachineNumber' THEN 'Machine Number'
									when @fieldname='MachineMakeID' THEN 'Make & Model'
									when @fieldname='Other7' THEN 'Current User'
									when @fieldname='StatusID' THEN 'Status'
									when @fieldname='Instalationdate' THEN 'Install Date'
									when @fieldname='Notes' THEN 'Accessories'
									when @fieldname='Framalink' THEN 'Computer Name'
									when @fieldname='Serialno' THEN 'Serial No'
									when @fieldname='Licenceno' THEN 'Lincense No'
									when @fieldname='CDNo' THEN 'CD No'
									when @fieldname='Other5' THEN 'CPU'
									when @fieldname='Other6' THEN 'RAM' 
									when @fieldname='BranchName' THEN 'Branch'
									when @fieldname='RMSDate' THEN 'Warranty Expire'
									when @fieldname='Guaranteedate' THEN 'Rental End Date'
									when @fieldname='Options' THEN 'Office Suite'
									when @fieldname='InterfaceScale' THEN 'MS Key'
									when @fieldname='Other1' THEN 'Other 1'
									when @fieldname='Other2' THEN 'Other 2'
									when @fieldname='Other3' THEN 'Other 3'
									when @fieldname='Other4' THEN 'Other 4'
									when @fieldname='IPAddress' THEN 'IP Address'
									when @fieldname='Other8' THEN 'HDD'
									when @fieldname='MachineDescription' THEN 'Machine Description'
									when @fieldname='URL' THEN 'URL'
									when @fieldname='ProjectID' THEN 'Project'
									when @fieldname='StaffMemberID' THEN 'Staff Member'
									else @fieldname end)+ ''''
	IF(@fieldType = 'datetime')
    BEGIN --START IF
    SELECT @SQL = @SQL +  ',convert(nvarchar(max),d.' + @fieldname + ',103)'
	SELECT @SQL = @SQL +  ',convert(nvarchar(max),i.' + @fieldname + ',103)'
    END  --END IF
    ELSE
    BEGIN --START ELSE
	  --
	IF((@fieldname = 'DivisionID')OR(@fieldname = 'MachineMakeID')OR(@fieldname = 'StatusID'))
	 BEGIN --START IF
		
		SELECT @SQL = @SQL +  ',(select Value from Lookup where Lookup.LookupID = d.'+@fieldname+')' 
	
		SELECT @SQL = @SQL +  ',(select Value from Lookup where Lookup.LookupID = i.'+@fieldname+')'
	 END  --END IF
	ELSE IF((@fieldname = 'EntityContactID'))

    BEGIN --START ELSE
		SELECT @SQL = @SQL +  ',(select ec.FirstName + '' '' + ec.Surname from EntityContact ec where ec.EntityContactID = d.'+@fieldname+')'
		SELECT @SQL = @SQL +  ',(select ec.FirstName + '' '' + ec.Surname from EntityContact ec where ec.EntityContactID = i.'+@fieldname+')'
    END
	
	ELSE IF((@fieldname = 'EntityID'))
    BEGIN --START ELSE
		SELECT @SQL = @SQL +  ',(select e.Company from Entity e where e.EntityID = d.'+@fieldname+')'
		SELECT @SQL = @SQL +  ',(select e.Company from Entity e where e.EntityID = i.'+@fieldname+')'
    END
	ELSE IF((@fieldname = 'StockID'))
    BEGIN --START ELSE
		SELECT @SQL = @SQL +  ',(select stk.StockCode from AccStock stk where stk.StockID = d.'+@fieldname+')'
		SELECT @SQL = @SQL +  ',(select stk.StockCode from AccStock stk where stk.StockID = i.'+@fieldname+')'
    END
	ELSE IF((@fieldname = 'ProjectID'))
    BEGIN --START ELSE
		SELECT @SQL = @SQL +  ',(select p.ProjectName from Projects p where p.ProjectID = d.'+@fieldname+')'
		SELECT @SQL = @SQL +  ',(select p.ProjectName from Projects p where p.ProjectID = i.'+@fieldname+')'
    END
	ELSE IF((@fieldname = 'StaffMemberID'))
    BEGIN --START ELSE
		SELECT @SQL = @SQL +  ',(select s.Firstname + '' '' + s.Surname from Staff s where s.StaffID = d.'+@fieldname+')'
		SELECT @SQL = @SQL +  ',(select s.Firstname + '' '' + s.Surname from Staff s where s.StaffID = i.'+@fieldname+')'
    END
	ELSE
    BEGIN --START ELSE
		SELECT @SQL = @SQL +  ',convert(nvarchar(max),d.' + @fieldname + ')'
		SELECT @SQL = @SQL +  ',convert(nvarchar(max),i.' + @fieldname + ')'
    END
	END 
	SELECT @SQL = @SQL +  ',i.Modifiedby'
    SELECT @SQL = @SQL +  ',''' + @UpdateDate + ''''
	SELECT @SQL = @SQL +  ',convert(nvarchar(max),' + @PKSelect + ')' 
	--SELECT @SQL = @SQL +  ',(NULL)' 
    SELECT @SQL = @SQL +  ' from #ins i full outer join #del d'
    SELECT @SQL = @SQL + @PKCols
       IF(@TYPE ='Update')
	   BEGIN
			SELECT @SQL = @SQL +  ' where ISNULL(i.' + @fieldname + ','''') <> ISNULL(d.' + @fieldname + ','''')' 
	   END
       EXEC (@SQL)
 END
  END
GO