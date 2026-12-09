/*********************************************
 * OPL 22.1.2.0 Model
 * Author: alex_
 * Creation Date: 10/04/2025 at 09:51:53
 *********************************************/

 //Sets
{string} FeedingStations = ...;

 //Parameters
int Capacity = ...;
int n = ...;
range Stops = 0..n;
float InstalationCost[FeedingStations] = ...;
float CFSTime[Stops] = ...;
float EnergyConsumption[Stops] = ...;
 
 //Decision variables
 dvar boolean amount[FeedingStations][Stops];
 dvar float+ time[Stops];
 dvar float+ CFSTransferCharge[Stops];  // actual charge from CFS at stop i
 
 //Objective
 dexpr float Cost =  sum(i in Stops) (sum(f in FeedingStations) amount[f][i]*InstalationCost[f]);
 minimize Cost;
 
 //Constraints
 subject to {
   forall(i in Stops) 
     sum(f in FeedingStations) amount[f][i] <= 1; // xi != yi
   forall(i in Stops)
     time[i] <= CFSTime[i]; // time <= allowed_time
   forall(f in FeedingStations)
     amount[f][0] <= 0; // no charging stations in terminal
   //forall(i in Stops)
     //(
     //Capacity - 
     //(sum(j in 1..i) EnergyConsumption[j]) + 
     //(sum(j in 1..i) amount["CFS"][j]*800*time[j]) + // amount*time <- NON LINEAR XXXXXXXX (try 800*time)
     //(sum(j in 1..i) amount["FFS"][j]*15)
     //)
     ///Capacity >= 0.6; // energy >= 60%
   forall(i in Stops) {
	 CFSTransferCharge[i] <= 800 * time[i];
	 CFSTransferCharge[i] <= 800 * amount["CFS"][i];
	 CFSTransferCharge[i] >= 800 * time[i] - 800 * (1 - amount["CFS"][i]);
   }
   forall(i in Stops)
	 (
	 Capacity - 
	 sum(j in 1..i) EnergyConsumption[j] + 
	 sum(j in 1..i) CFSTransferCharge[j] + 
	 sum(j in 1..i) amount["FFS"][j]*15
	 ) / Capacity >= 0.6;
   forall(i in Stops)
     (
	 Capacity - 
	 sum(j in 1..i) EnergyConsumption[j] + 
	 sum(j in 1..i) CFSTransferCharge[j] + 
	 sum(j in 1..i) amount["FFS"][j]*15
	 ) <= Capacity; // energy <= capacity (30)
 }