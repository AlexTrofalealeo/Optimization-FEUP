/*********************************************
 * OPL 22.1.2.0 Model
 * Author: alex_
 * Creation Date: 22/02/2025 at 10:39:12
 *********************************************/

 //Sets
{string} Units = ...;
{string} GasolineTypes = ...;
{string} CrudeTypes = ...;

 //Parameters
 float Profit[GasolineTypes] = ...;
 float Production[Units][GasolineTypes] = ...;
 float MinProduction[GasolineTypes] = ...;
 float Stock[CrudeTypes] = ...;
 float Materials[Units][CrudeTypes] = ...;
 
 //Decision variables
 dvar float+ amount[Units];
 
 dexpr float TotalProfit = sum(i in Units) amount[i]*(sum(j in GasolineTypes) Profit[j]*Production[i][j]);
 
 //Objective
 maximize TotalProfit;
 
 //Constraints
 subject to {
   forall(j in GasolineTypes)
     sum(i in Units) Production[i][j]*amount[i] >= MinProduction[j];
   forall(j in CrudeTypes)
     sum(i in Units) Materials[i][j]*amount[i] <= Stock[j];
 }
 