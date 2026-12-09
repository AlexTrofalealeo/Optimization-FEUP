/*********************************************
 * OPL 22.1.2.0 Model
 * Author: alex_
 * Creation Date: 24/04/2025 at 09:30:12
 *********************************************/

 //Sets
{int} Years = ...;
{int} Mines = ...;

 //Parameters
int Royalties[Mines] = ...;
int MaxProduction[Mines] = ...;
float Qualities[Mines] = ...;
float RequiredQualities[Years] = ...;
int Price = ...;
float DiscountRate = ...;
 
 //Decision variables
 dvar boolean mine[Mines][Years]; 
 dvar boolean stop[Mines][Years];
 dvar float quantity[Mines][Years];
 
 //Objective
 dexpr float profit = 
 	sum(y in Years) 
 	( 
 		(sum(m in Mines) quantity[m][y]*Price) - 
 		(sum(m in Mines) (1-stop[m][y])*Royalties[m]) 
 	) * pow(1-DiscountRate,y-1);
 	
 maximize profit;
 
 //Constraints
 subject to {
  forall(y in Years) 
   	sum(m in Mines) mine[m][y] <= 3;
   	
  forall(y in Years) 
   	forall(m in Mines) {
   	  quantity[m][y] >= 0;
   	  quantity[m][y] <= MaxProduction[m]*mine[m][y];
    }   	  
      
  forall(m in Mines) {
   	stop[m][2] >= stop[m][1];
   	stop[m][3] >= stop[m][2];
   	stop[m][4] >= stop[m][3];
   	stop[m][5] >= stop[m][4];
  }   
  
  forall(y in Years)
    forall(m in Mines)
      stop[m][y] <= 1-mine[m][y];	
  
  forall(y in Years) 
   	(sum(m in Mines) quantity[m][y]*Qualities[m]) == RequiredQualities[y]*(sum(m in Mines) quantity[m][y]);
 }