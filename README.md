# Queueing Simulation Part 3: Reneging and Analysis

Authors: Blake Smith & Verity Koppe

Date updated: 4/28/2026

The baseline M/M/1 script had numerous edits and additions to 
implement the ability for a customer to renege. A new event class
named `Renege.m` was created to represent customers losing patience
and leaving. Another class named `ServiceQueueRenege.m` was developed 
from the baseline system but adds a RenegeRate and RenegeDist. The
handle_arrival method was modified to schedule renege events for any
customer entering the queue. A handle_renege method had to be created
to remove customers from the waiting list if their patience timer runs
out before they reach the server. The simulation logging was also 
updated to track the total customers that reneged. 

`Run_ServiceQueue_baseline.m` is a live script that computes the
theoretical and simulation data for an M/M/1 queue. It establishes
the baseline for the number of customers in the system and wait
times without a reneging feature.

`Run_ServiceQueueRenege.m` is a live script that implements reneging into
the baseline script mentioned above. It computes complex Pn values using
hypergeometric functions and compares them with simulation data. This 
script shows the reduction in office congestion at a cost of a loss of
customers. 

# Part 4 Extension: M/G/1 with Gamma-Distributed Renege

A further extension was developed to analyze the impact of non-exponential 
distributions on system performance. 

`ServiceQueueRenegeGamma.m` is an inherited class that modifies the reneging
process from a memoryless exponential distribution to a Gamma Erlang-2 
distribution. This models the effects of a predictable grace period before
the probability of reneging increases.

`Run_ServiceQueueRenege_Gamma.m` is the file that executes the Part 4 
extension simulation and compares it to Part 3. The script computes 
theoretical Pn values using a state-dependent recursive approach to account
for unique behavior of Gamma reneging. 








A queueing simulation in Matlab.

This is an M/M/1 queue simulation.
The overall architecture is event driven.

The main class is `ServiceQueue`.
It maintains a list of events, ordered by the time that they occur.
There is one `Arrival` scheduled at any time that represents the arrival of the next customer.
When a customer reaches the front of the waiting queue, they can be moved to a service station.
Once a customer moves into a service slot, a `Departure` event for that customer is scheduled.
There should be one `Departure` event scheduled for each busy service station.
There is one `RecordToLog` scheduled at any time that represents the next time statistics will be added to the log table.

FYI: The use of "queueing" rather than "queuing" is for consistency with the textbook.
