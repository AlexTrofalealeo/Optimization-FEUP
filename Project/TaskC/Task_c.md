# Task c)

### Table of Contents
1. [10% late -> 30% failed](#c1-10-late---30-failed)
2. [maintenance week 2 -> maintenance week 4](#c2-maintenance-week-2---maintenance-week-4)
3. [DelayCost dependent on the amount of weeks late](#c3-delaycost-dependent-on-the-amount-of-weeks-late)
4. [Allow excess Production Time at a price](#c4-allow-excess-production-time-at-a-price)
5. [Allow excess Setups at a price](#c5-allow-excess-setups-at-a-price)
6. [Limit Failed orders per Product](#c6-limit-failed-orders-per-product)
7. [Stop perishable Products](#c7-stop-perishable-products)
8. [Divide production](#c8-divide-production)

## c1) 10% late -> 30% failed

`.mod`
```javascript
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
  
  // number of orders failed must not be more than 10% of total deliveries
  sum(p in Products) (sum(d in Weeks) failed[p][d]) <= DeliveryPercentage*sum(p in Products) (sum(d in Weeks) (sum(w in Weeks) order[p][d][w]));	 
  
 }


execute
 {
   var f = new IloOplOutputFile("results_c1.txt");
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

```

`.dat`
```javascript
/*********************************************
 * OPL 22.1.2.0 Data
 * Author: alex_
 * Creation Date: 08/05/2025 at 00:30:59
 *********************************************/

//Sets
Products = {1, 2, 3, 4, 5, 6};
Weeks = {1, 2, 3, 4};

//Parameters
Quantity = [
	[120, 200, 0, 100],
	[200, 150, 0, 130],
	[100, 200, 250, 0],
	[0, 0, 100, 80],
	[0, 0, 150, 100],
	[0, 50, 50, 80]
];

DelayCost = [
	2,
	3,
	1.5,
	2.5,
	1,
	3
];

FailureCost = [
	8,
	12,
	5,
	12,
	4,
	11
];

SetupCost = [
	1,
	2,
	2,
	1.5,
	2,
	2
];

SetupTime = [
	3.5,
	3.1,
	3.8,
	3.2,
	3.7,
	2.9
];

ProdRate = [
	14,
	21,
	15,
	12,
	13,
	11
];

ProdAvailability = [
	40,
	35,
	40,
	40,
];

DeliveryPercentage = 0.3;

MaxSetupsPerWeek = 3;
```

[results_c1](results_c1.txt)

## c2) maintenance week 2 -> maintenance week 4
`.dat`
```javascript
/*********************************************
 * OPL 22.1.2.0 Data
 * Author: alex_
 * Creation Date: 08/05/2025 at 00:30:59
 *********************************************/

//Sets
Products = {1, 2, 3, 4, 5, 6};
Weeks = {1, 2, 3, 4};

//Parameters
Quantity = [
	[120, 200, 0, 100],
	[200, 150, 0, 130],
	[100, 200, 250, 0],
	[0, 0, 100, 80],
	[0, 0, 150, 100],
	[0, 50, 50, 80]
];

DelayCost = [
	2,
	3,
	1.5,
	2.5,
	1,
	3
];

FailureCost = [
	8,
	12,
	5,
	12,
	4,
	11
];

SetupCost = [
	1,
	2,
	2,
	1.5,
	2,
	2
];

SetupTime = [
	3.5,
	3.1,
	3.8,
	3.2,
	3.7,
	2.9
];

ProdRate = [
	14,
	21,
	15,
	12,
	13,
	11
];

ProdAvailability = [
	40,
	40,
	40,
	35,
];

DeliveryPercentage = 0.1;

MaxSetupsPerWeek = 3;


```

[results_c2](results_c2.txt)

## c3) DelayCost dependent on the amount of weeks late
`.mod`
```javascript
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
	sum(p in Products, d in Weeks, w in Weeks: w > d)
  		(DelayCost[p] + pow(1- (w - d),2)) * late[p][d];
  		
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

}


execute
 {
   var f = new IloOplOutputFile("results_c3.txt");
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

```

[results_c3](results_c3.txt)

## c4) Allow excess Production Time at a price

`.mod`
```javascript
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
dvar int overuse[Weeks];
 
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
dexpr float costOveruse =
	sum(w in Weeks)
	  	overuse[w];

dexpr float costs = costDelay + costFailure + costSetup + costOveruse;
 	
minimize costs;

//Constraints
subject to {
  
  // production time can't exceed line availability
  forall(w in Weeks)
  	sum(p in Products) (
  		sum(d in Weeks) (order[p][d][w] * Quantity[p][d]) / ProdRate[p] + 
                      production[p][w] * SetupTime[p]) <= ProdAvailability[w] +overuse[w];
                      
  forall(w in Weeks) overuse[w] >=0;                    
  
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
  
 }


execute
 {
   var f = new IloOplOutputFile("results_c4.txt");
   f.writeln("=== Production Plan ===");
   f.writeln( "Total Cost: ", costs );
   f.writeln( "	Delay Cost: ", costDelay );
   f.writeln( "	Failure Cost: ", costFailure );
   f.writeln( "	Setup Cost: ", costSetup );
   f.writeln( "	Overuse Cost: ", costOveruse );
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


```

[results_c4](results_c4.txt)

## c5) Allow excess Setups at a price

`.mod`
```javascript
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
dvar int extrasetups[Weeks];
 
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
dexpr float costExtraSetups =
	sum(w in Weeks)
	  	extrasetups[w];

dexpr float costs = costDelay + costFailure + costSetup + costExtraSetups;
 	
minimize costs;

//Constraints
subject to {
  
  // production time can't exceed line availability
  forall(w in Weeks)
  	sum(p in Products) (
  		sum(d in Weeks) (order[p][d][w] * Quantity[p][d]) / ProdRate[p] + 
                      production[p][w] * SetupTime[p]) <= ProdAvailability[w];
                      
  forall(w in Weeks) extrasetups[w] >=0;                    
  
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
  	sum(p in Products) production[p][w] <= MaxSetupsPerWeek + extrasetups[w];
  
  // number of orders delivered late must not be more than 10% of total deliveries
  sum(p in Products) (sum(d in Weeks) late[p][d]) <= DeliveryPercentage*sum(p in Products) (sum(d in Weeks) (sum(w in Weeks) order[p][d][w]));	 
  
 }


execute
 {
   var f = new IloOplOutputFile("results_c5.txt");
   f.writeln("=== Production Plan ===");
   f.writeln( "Total Cost: ", costs );
   f.writeln( "	Delay Cost: ", costDelay );
   f.writeln( "	Failure Cost: ", costFailure );
   f.writeln( "	Setup Cost: ", costSetup );
   f.writeln( "	Extra Setups Cost: ", costExtraSetups );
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
```

[results_c5](results_c5.txt)

## c6) Limit Failed orders per Product

`.mod`
```javascript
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
   var f = new IloOplOutputFile("results_c6.txt");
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

```

[results_c6](results_c6.txt)

## c7) Stop perishable Products

`.mod`
```javascript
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

}


execute
 {
   var f = new IloOplOutputFile("results_c7.txt");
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
	      else {
	        for (var w in Weeks)
	          if (order[p][d][w] == 1 && w<d)
	          	f.writeln("EARLY (Week: ", w, ")");
          }	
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

```

[results_c7](results_c7.txt)

## c8) Divide production

`.mod`
```javascript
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
dvar int quantity_produced[Products][Weeks][Weeks];
 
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
  		sum(d in Weeks) (quantity_produced[p][d][w]) / ProdRate[p] + 
                      production[p][w] * SetupTime[p]) <= ProdAvailability[w];
                      
  forall(p in Products, d in Weeks) {
    // every production must be finished
    sum(w in Weeks) quantity_produced[p][d][w] == Quantity[p][d]*(1-failed[p][d]);
    
    // order can be set to 1 only once, once the production is complete
    forall(w in Weeks) {
      sum(w1 in Weeks : w1<=w) quantity_produced[p][d][w1] >= (order[p][d][w]+ sum(w1 in Weeks : w1<w)order[p][d][w1])*Quantity[p][d];
    } 
    
    // if production happens, then some order must be 1     
    sum(w in Weeks) order[p][d][w]*Quantity[p][d]>=sum(w in Weeks)quantity_produced[p][d][w];
    
    // quantity produced must be between 0 and Quantity
    forall(w in Weeks) {
      quantity_produced[p][d][w] >= 0;
      quantity_produced[p][d][w] <= Quantity[p][d];
    }    
  }  
  
  forall(p in Products, d in Weeks)
    sum(w in Weeks) order[p][d][w] <= 1;  
  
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
  	sum(d in Weeks) quantity_produced[p][d][w] <= sum(d in Weeks)Quantity[p][d] * production[p][w];
  
  // max 3 setups per week	
  forall(w in Weeks)
  	sum(p in Products) production[p][w] <= MaxSetupsPerWeek;
  
  // number of orders delivered late must not be more than 10% of total deliveries
  sum(p in Products) (sum(d in Weeks) late[p][d]) <= DeliveryPercentage*sum(p in Products) (sum(d in Weeks) (sum(w in Weeks) order[p][d][w]));	 

}


execute
 {
   var f = new IloOplOutputFile("results_c8.txt");
   f.writeln("=== Production Plan ===");
   f.writeln( "Total Cost: ", costs );
   f.writeln( "	Delay Cost: ", costDelay );
   f.writeln( "	Failure Cost: ", costFailure );
   f.writeln( "	Setup Cost: ", costSetup );
   f.writeln(  );
   
   f.writeln("=== Order Delivery Results ===");
   f.writeln("_______________________________________________________________________________"); 
	for (var d in Weeks) {
	  for (var p in Products)
	    if (Quantity[p][d] > 0) {
	      f.write("[ Product: ", p, ", Requested Week: ", d, " ](Qty: ", Quantity[p][d], ") -> ");
	      if (failed[p][d] == 1)
	        f.writeln("FAILED");
	      else if (late[p][d] == 1) {
	        f.write("LATE");
	        for (var w in Weeks)
	          if (quantity_produced[p][d][w]>0 && quantity_produced[p][d][w]<Quantity[p][d]) {
	            f.writeln(" (Produced now: ", quantity_produced[p][d][w], ")");
	            f.write("[ Product: ", p, ", Requested Week: ", d, " ](Qty: ", Quantity[p][d], ") -> LATE");
              }	            
	          if (order[p][d][w] == 1)
	          	f.writeln(" (Week: ", w, ")");
          }	          	
	      else if (order[p][d][d] == 1)
	        f.writeln("ON TIME");
	      else
	        f.writeln("DELIVERED (UNSPECIFIED WEEK)"); // fallback in case something went wrong
       	  for (var w in Weeks) {
	        if (w > d && quantity_produced[p][w][d]>0) {
	          f.writeln("[ Product: ", p, ", Requested Week: ", w, " ](Qty: ", Quantity[p][d], ") -> PRE-PRODUCED (Produced now: ", quantity_produced[p][w][d], ")");
	        }
	      }       
	    }
	  f.writeln("_______________________________________________________________________________");  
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

```

[results_c8](results_c8.txt)