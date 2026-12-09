/*********************************************
 * OPL 22.1.2.0 Model
 * Author: alex_
 * Creation Date: 08/05/2025 at 00:30:59
 *********************************************/

//Sets
{int} Products = ...;
{int} Weeks = ...;

//Parameters
int Quantity[Products][Weeks] = ...;
float DelayCost[Products] = ...;
float FailureCost[Products] = ...;
float SetupCost[Products] = ...;
float SetupTime[Products] = ...;
int ProdRate[Products] = ...;
int ProdAvailability[Weeks] = ...;
float DeliveryPercentage = ...;
int MaxSetupsPerWeek = ...;

//Decision variables
dvar boolean order[Products][Weeks][Weeks]; 
dvar boolean failed[Products][Weeks];
dvar boolean late[Products][Weeks];
dvar boolean production[Products][Weeks];
 
//Objective
dexpr float costDelay = 
	sum(p in Products) (
		sum(w in Weeks) (
			DelayCost[p]*late[p][w]
		)
	);
dexpr float costFailure = 
	sum(p in Products) (
		sum(w in Weeks) (
			FailureCost[p]*failed[p][w]
		)
	);
dexpr float costSetup = 
	sum(p in Products) (
		sum(w in Weeks) (
			SetupCost[p]*production[p][w]
		)
	);
dexpr float costs = costDelay + costFailure + costSetup;
 	
minimize costs;

//Constraints
subject to {
  
  // production time can't exceed line availability
  forall(w in Weeks)
  	sum(p in Products) (
  		sum(d in Weeks) (order[p][d][w] * Quantity[p][d]) / ProdRate[p] + 
                      production[p][w] * SetupTime[p]) <= ProdAvailability[w];
  
  // if quantity=0 it's not late or failed              
  forall(p in Products, d in Weeks){
  	sum(w in Weeks) order[p][d][w] <= Quantity[p][d];
  	failed[p][d] <= Quantity[p][d];
  	late[p][d] <= Quantity[p][d];
  }  	
  
  // orders can't be produced before the delivery week
  forall(p in Products, d in Weeks)
  	sum(w in Weeks : w < d) order[p][d][w] == 0;
  	
  // failed if order wasn't produced  	
  forall(p in Products, d in Weeks)
  	sum(w in Weeks) order[p][d][w]*Quantity[p][d] == (1-failed[p][d])*Quantity[p][d];  
  
  // late if order was produced after the requested week
  forall(p in Products, d in Weeks) {
  	late[p][d] >= sum(w in Weeks : w > d) order[p][d][w];
  	late[p][d] <= 1-failed[p][d];
  }  	
  
  // production if at least one order of p is produced in week w
  forall(p in Products, w in Weeks)
  	sum(d in Weeks) order[p][d][w] <= w*production[p][w];
  
  // max 3 setups per week	
  forall(w in Weeks)
  	sum(p in Products) production[p][w] <= MaxSetupsPerWeek;
  
  // number of orders delivered late must not be more than 10% of total deliveries
  sum(p in Products) (sum(d in Weeks) late[p][d]) <= DeliveryPercentage*sum(p in Products) (sum(d in Weeks) (sum(w in Weeks) order[p][d][w]));	 
	
  // max one failed per product
  forall(p in Products)
  	sum(d in Weeks) failed[p][d] <= 1;
}


execute
 {
   var f = new IloOplOutputFile("results_c2.txt");
   f.writeln("=== Production Plan ===");
   f.writeln( "Total Cost: ", costs );
   f.writeln( "	Delay Cost: ", costDelay );
   f.writeln( "	Failure Cost: ", costFailure );
   f.writeln( "	Setup Cost: ", costSetup );
   f.writeln(  );
   
   f.writeln("=== Order Delivery Results ===");
   f.writeln("____________________________________________________________"); 
	for (var d in Weeks) {
	  for (var p in Products)
	    if (Quantity[p][d] > 0) {
	      f.write("[ Product: ", p, ", Requested Week: ", d, " ](Qty: ", Quantity[p][d], ") -> ");
	      if (failed[p][d] == 1)
	        f.writeln("FAILED");
	      else if (late[p][d] == 1) {
	        f.write("LATE");
	        for (var w in Weeks)
	          if (order[p][d][w] == 1)
	          	f.writeln(" (Week: ", w, ")");
          }	          	
	      else if (order[p][d][d] == 1)
	        f.writeln("ON TIME");
	      else
	        f.writeln("DELIVERED (UNSPECIFIED WEEK)"); // fallback in case something went wrong
	    }
	  f.writeln("____________________________________________________________");  
 	}	  
    
  f.writeln(  );
  
  f.writeln("=== Orders Delivered Late ===");
  for (var d in Weeks)
  	for (var p in Products)
      if (late[p][d] == 1)
        f.writeln("[ Product: ", p, ", Requested Week: ", d, " ] -> delivered late (LATE)");

  f.writeln();

  f.writeln("=== Orders Failed ===");
  for (var d in Weeks)
  	for (var p in Products)
      if (failed[p][d] == 1)
        f.writeln("[ Product: ", p, ", Requested Week: ", d, " ] -> NOT delivered (FAILED)");

  f.writeln();

  f.writeln("=== Products Produced Per Week ===");
  for (var w in Weeks) {
    f.writeln("Week ", w, ":");
    for (var p in Products)
      if (production[p][w] == 1)
        f.writeln("  Product ", p);
  } 
   
   f.close();
 }