SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE View [dbo].[V_Dynamics_PopProducts]
as

SELECT 
                DSI.ID,   
                DSI.SerialNo as [Serial No_], 
                DSI.[Description] as [Description],
                DSI.DealType as [Type Of Deal], 
                DSI.FinanceCompany as [Finance Company], 
                DSI.RentalPeriod as [Rental Period], 
                DSI.RentalEnd as [Rental End], 
                RentalStart as [Rental Start],
DSI.Company,
l.LookupID as DivisionID,
                DSI.AnnualEscalation as [Annual Escalation], 
                convert(money,DSI.InitialRental) as [Initial Rental],
                --DSI.ServiceItemBlocked as [Service Item Blocked], 
                --DSI.ContractStatus as [Contract Status],
                DSI.ShiptoAddress as [Ship To Address],
                DSI.ShiptoAddress2 as [Ship To Address 2],
                DSI.ShiptoCity as [Ship to City],
                DSI.ShiptoName  as [Ship to Name],
				DSI.CustomerNo as [Customer Number]
FROM Dynamics_ServiceItem DSI WITH(NOLOCK)
Left join Lookup l on DSI.Company = l.Value
--{where}

GO