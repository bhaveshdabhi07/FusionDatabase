SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[v_OnlineJobMachine]
AS
SELECT     MD.MachineConfigID, E.Company, ISNULL(EC.FirstName, '') AS [First Name], ISNULL(EC.Surname, '') AS Surname, ISNULL(AccS.StockCode, '') 
                      + ' - ' + ISNULL(AccS.StockDescription, '') AS Machine, MD.MachineNumber AS [Machine Number], MD.MachineDescription AS [Machine Description], 
                      LM.Machine AS [Machine Model], ISNULL(MD1.MachineNumber, '') + ' - ' + ISNULL(MD1.MachineDescription, '') AS [Master Machine], LS.Value AS Status, 
                      AccS.StockCode AS [Stock Code], LF.Folder, LT.Feeder, LB.Label, LE.Letter, I.Ink, MD.Options, MD.InterfaceScale AS [Interface Scale], 
                      MD.Framalink AS [Frama Link No], MD.Serialno AS [Serial No], MD.Licenceno AS [Licence No], MD.CDNo, ISNULL(MD.CostCentre, '') AS [Cost Centre], 
                      ISNULL(MD.Valuesettings, '') AS [Value Settings], ISNULL(MD.TownDie, '') AS [Town Die], CASE WHEN MD.IObase = 0 THEN 'No' ELSE 'Yes' END AS [IO Base], 
                      CASE WHEN MD.Tarrifs = 0 THEN 'No' ELSE 'Yes' END AS Tariff, CASE WHEN MD.Statsonline = 0 THEN 'No' ELSE 'Yes' END AS [Stats Online Software], 
                      CASE WHEN MD.Statsoffline = 0 THEN 'No' ELSE 'Yes' END AS [Stats Offline Software], CONVERT(VARCHAR, MD.Contractrenewaldate, 103) AS [Contract Date], 
                      CONVERT(VARCHAR, MD.Instalationdate, 103) AS [Instalation Date], CONVERT(VARCHAR, MD.Guaranteedate, 103) AS [Guarantee Date], CONVERT(VARCHAR, 
                      MD.RMSDate, 103) AS [RMS Date], CONVERT(VARCHAR, MD.CreatedDate, 103) AS [Created Date], E.EntityID, EC.EntityContactID, MD.StatusID
FROM         dbo.MachineDetails AS MD LEFT OUTER JOIN
                          (SELECT     L.LookupID, LP.LinkLookupID AS ID, L.Value AS Machine
                            FROM          dbo.Lookup AS L LEFT OUTER JOIN
                                                   dbo.LinkLookup AS LP ON L.LookupID = LP.LinkedTo) AS LJ ON LJ.ID = MD.ModelTypeID LEFT OUTER JOIN
                          (SELECT     LinkLookupID, Value AS Machine
                            FROM          dbo.LinkLookup) AS LM ON LM.LinkLookupID = MD.ModelTypeID LEFT OUTER JOIN
                          (SELECT     LinkLookupID, Value AS Folder
                            FROM          dbo.LinkLookup AS LinkLookup_5) AS LF ON LF.LinkLookupID = MD.FolderTypeID LEFT OUTER JOIN
                          (SELECT     LinkLookupID, Value AS Feeder
                            FROM          dbo.LinkLookup AS LinkLookup_4) AS LT ON LT.LinkLookupID = MD.FeederType LEFT OUTER JOIN
                          (SELECT     LinkLookupID, Value AS Label
                            FROM          dbo.LinkLookup AS LinkLookup_3) AS LB ON LB.LinkLookupID = MD.LabelTypeID LEFT OUTER JOIN
                          (SELECT     LinkLookupID, Value AS Letter
                            FROM          dbo.LinkLookup AS LinkLookup_2) AS LE ON LE.LinkLookupID = MD.LetteroppenerID LEFT OUTER JOIN
                          (SELECT     LinkLookupID, Value AS Ink
                            FROM          dbo.LinkLookup AS LinkLookup_1) AS I ON I.LinkLookupID = MD.InkCatridgeID LEFT OUTER JOIN
                          (SELECT     StockID, StockCode, StockDescription
                            FROM          dbo.AccStock) AS AccS ON AccS.StockID = MD.StockID LEFT OUTER JOIN
                      dbo.Entity AS E ON E.EntityID = MD.EntityID LEFT OUTER JOIN
                      dbo.EntityContact AS EC ON EC.EntityContactID = MD.EntityContactID LEFT OUTER JOIN
                      dbo.MachineDetails AS MD1 ON MD1.MachineConfigID = MD.MasterMachineID LEFT OUTER JOIN
                      dbo.Lookup AS LS ON LS.Class LIKE 'MachineStatus' AND LS.LookupID = MD.StatusID

GO