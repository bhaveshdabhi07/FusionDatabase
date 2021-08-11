SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[v_EntityMachineDetails]
AS
Select DISTINCT
	MD.EntityID,
	L.LinkLookupID AS [MachineID],
	L.Value AS MachineValue
FROM LinkLookup L
LEFT JOIN MachineDetails MD On MD.ModelTypeID = L.LinkLookupID
LEFT JOIN JobMachine JM ON JM.MachineID = L.LinkLookupID
WHERE ISNULL(MD.EntityID, 0) <> 0
GO