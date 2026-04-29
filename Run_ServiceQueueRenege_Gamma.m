%[text] # Run samples of the ServiceQueue simulation Verity and Blake
%[text] Date updated: 4/28/2026
%[text] Collect statistics and plot histograms along the way.
PictureFolder = "Pictures";
mkdir(PictureFolder);
%%
%[text] ## Set up
%[text] # Equilibrium Distribution Set Up
%[text] These calculations are in hours.
%[text] The mean renege  time is 15 minutes for each customer. 
%[text] renege rate : theta = a : 1/15 per hour
%[text] lambda\_s: average rate that customers are served
%[text] rate: lambda : customer arrival rate:
%[text] pi\_s: portion of arrivals that recieve service: 
%[text] total arrivals - pi\_s : renege rate
%[text] proportion of event = event\_a/event\_total
%[text] patients arrive at a mean rate of 2 per hour
%[text] Arrival rate: lambda:  2       per hour
%[text] renege rate : theta = a :   15 per hour  15/60 = 4 per hour
lambda = 2 ;
theta = 4;
%[text] Departure (service) rate: average of  20 minutes for the one doctor on duty to treat a patient so 20/60 per hour
%[text] $&dollar&;E\[S\] = \\frac{1}{\\mu} = \\frac{1}{3}&dollar&;$
mu = 3;
%[text] Number of serving stations
s = 1;
%[text] Run 100 samples of the queue.
NumSamples = 100;
%[text] Each sample is run up to a maximum time.
%[text] 8 hour shift 
%[text] Since the simulation is in hours, I inputted 8 here.
MaxTime = 8;
%[text] Make a log entry every so often
LogInterval = 1/60;
%%
%[text] ## Numbers from theory for M/G/1 with reneging
%[text] 
%[text] To model the system accurately, we approximate the state-dependent departure rate. In this extension, the service distribution is Gamma ($&dollar&;\\alpha = 2 &dollar&;$), but the departure rate from any state n must account for both the server and the patients leaving the queue (reneging).
%[text] $&dollar&;\\lambda = 2&dollar&;: Arrival Rate$
%[text] $&dollar&;\\mu = 3&dollar&;: Service Rate$
%[text] $&dollar&;\\theta = 4&dollar&;: Reneging Rate (15 min mean)$
%[text] $&dollar&;\\alpha = 2&dollar&;: Shape parameter for Erlang-2 service$
%[text] 
%[text] For $n\\ge 1${"editStyle":"visual"}, the rate at which the system moves from state $n${"editStyle":"visual"} to $n-1\\;${"editStyle":"visual"}is
%[text] $d\_n =\\mu +(n-1)\\theta${"editStyle":"visual"}
%[text] 
%[text] Using the local balance equations, the probability of finding the system in state n is calculated recursively
%[text] $&dollar&;&dollar&;P\_n = P\_0 \\prod\_{i=1}^{n} \\frac{\\lambda}{\\mu + (i-1)\\theta}&dollar&;&dollar&;$
%[text] Note: $P\_0${"editStyle":"visual"} is found by normalizing the sum of all probabilities to 1
%[text] 
%[text] Since the departure rate is state-dependent, we utilize the expected value definitions rather than the standard P-K formulas
%[text] $&dollar&;&dollar&;L = \\sum\_{n=0}^{\\infty} n P\_n&dollar&;&dollar&;$
%[text] $L\_q =L-(1-P\_0 )${"editStyle":"visual"}
%[text] 
%[text] Because reneging occurs, we must use the effective arrival rate $\\lambda\_{\\mathrm{eff}}${"editStyle":"visual"} to find wait times and use Little's Law
%[text] $\\lambda\_{eff} =\\lambda (1-P\_{loss} )${"editStyle":"visual"}
%[text] $&dollar&;&dollar&;W = \\frac{L}{\\lambda\_{eff}}, \\quad W\_q = \\frac{L\_q}{\\lambda\_{eff}}&dollar&;&dollar&;$
%[text] 
% Calculating the P_n s

% State-Dependent Theory for Reneging
% lambda = 2, mu = 3, theta = 4 (15 min mean)

% For an M/G/1 with reneging, we approximate the state-dependent 
% departure rate as: d_n = mu + (n-1)*theta for n >= 1

P_theory = zeros(1, 6);
term = zeros(1, 6);
term(1) = 1; % P0 placeholder

for n = 1:5
    % Each state's weight is lambda / (mu + (n-1)*theta)
    term(n+1) = term(n) * (lambda / (mu + (n-1)*theta));
end

% Normalize so the sum of probabilities equals 1
P_theory = term / sum(term); 

% Update the P variable used for the table and plots
P = P_theory;

% This plot shows a comparison between the two distributions:

figure('Name', 'Renege Distribution Comparison');
t_plot = linspace(0, 1, 500);

% Part 3: Exponential (mean = 1/theta = 0.25)
renege_exp = exppdf(t_plot, 0.25);

% Part 4: Gamma/Erlang-2 (k=2, theta_scale = mean/k = 0.125)
renege_gamma = gampdf(t_plot, 2, 0.125);

plot(t_plot*60, renege_exp, '--', 'Color', [1, 0.5, 0], 'LineWidth', 2); hold on;
plot(t_plot*60, renege_gamma, 'b-', 'LineWidth', 2);

grid on;
xlabel('Time in Waiting Room (Minutes)');
ylabel('Probability Density');
title('Patience Distribution: Exponential vs. Gamma');
legend('Part 3: Exponential (Random)', 'Part 4: Gamma (Consistent)');
xline(15, '--k', 'Mean Patience (15m)');

% Calculate L from the P_n distribution
n_states = 0:5;
L_g = sum(n_states .* P);

% Calculate Lq
% Lq = L - (Probability the server is busy)
% In our case, the probability the server is busy is (1 - P0)
Lq_g = L_g - (1 - P(1));

% Theoretical fraction served is 1 - P(at the renege limit)
% Since we calculated P up to n=5, we can approximate:
W_g = L_g / (lambda * (1 - P(end)));
Wq_g = Lq_g / (lambda * (1 - P(end)));


load('RenegeTheoreticalResults.mat'); % dont touch this please
%This loads the L W Lq Wq and Pn calculations from the
%Run_ServiceQueueRenege.m file so we can print them out for comparison
% The variables from this space have the same name just with an extra
% constant in the front of it
%In this code we have P0 but in the loaded file we have the variable called
%PP0
MM1_L = LL; %These are from Run_ServiceQueueRenege.m
MM1_W = WW;
MM1_Wq = WWq;
MM1_Lq = LLq;

    fprintf('***** The following are theory calculations for GAMMA *****')
    fprintf('L: %.4f customers',L_g);
    fprintf('W: %.4f hours (%.2f mins)\n',W_g,W_g * 60);
    fprintf('Lq: %.4f customers',Lq_g);
    fprintf('Wq: %.4f hours (%.2f mins)\n',Wq_g,Wq_g* 60);

%comparing theoretical and simulation values
    fprintf("*****************************************************************************");   
     fprintf("**                                                                         **");
     fprintf("**             Comparing Theoretical M/M/1  and M/G/1 Values               **");
     fprintf("**                                                                         **");
     fprintf("*****************************************************************************");

% Header with fixed spacing
fprintf('%-18s %-18s %-18s %-18s\n', 'n', 'M/M/1', 'M/G/1', 'Error Percent');

fprintf("P_n Values");
% Data rows using fixed-width floats
for n=1:6
    j = n-1;
    Error_Percentage_1 =  (abs(P(n) - PP(n))./P(n))*100;
    fprintf('%-18d %-18.4f %-18.4f %-18.4f\n', j, PP(n), P(n), Error_Percentage_1);
end

fprintf("L, W, Lq, Wq Values");
    Error_Percentage_2 =  (abs(L_g - MM1_L)./MM1_L)*100;           
    fprintf('%-18s %-18.4f %-18.4f %-18.4f\n', "L Values", MM1_L, L_g, Error_Percentage_2);

    Error_Percentage_3 =  (abs(W_g - MM1_W)./MM1_W)*100;           
    fprintf('%-18s %-18.4f %-18.4f %-18.4f\n', "W Values", MM1_W, W_g, Error_Percentage_3);


    Error_Percentage_4 =  (abs(Lq_g - MM1_Lq)./MM1_Lq)*100;           
    fprintf('%-18s %-18.4f %-18.4f %-18.4f\n', "Lq Values", MM1_Lq, Lq_g, Error_Percentage_4);


    Error_Percentage_5 =  (abs(Wq_g - MM1_Wq)./MM1_Wq)*100;           
    fprintf('%-18s %-18.4f %-18.4f %-18.4f\n', "Wq Values", MM1_Wq, Wq_g, Error_Percentage_5);

%%
%[text] ## Run simulation samples
%[text] This is the most time consuming calculation in the script, so let's put it in its own section.  That way, we can run it once, and more easily run the faster calculations multiple times as we add features to this script.
%[text] Reset the random number generator.  This causes MATLAB to use the same sequence of pseudo-random numbers each time you run the script, which means the results come out exactly the same.  This is a good idea for testing purposes.  Under other circumstances, you probably want the random numbers to be truly unpredictable and you wouldn't do this.
rng("default");
%[text] We'll store our queue simulation objects in this list.
QSamples = cell([NumSamples, 1]);
%[text] The statistics come out weird if the log interval is too short, because the log entries are not independent enough.  So the log interval should be long enough for several arrival and departure events happen.
for SampleNum = 1:NumSamples
    fprintf("Working on sample %d\n", SampleNum);
    q = ServiceQueueRenegeGamma( ...
        ArrivalRate=lambda, ...
        DepartureRate=mu, ...
        NumServers=s, ...
        LogInterval=LogInterval);
    q.schedule_event(Arrival(random(q.InterArrivalDist), Customer(1)));
    run_until(q, MaxTime);
    QSamples{SampleNum} = q;
end
%%
%[text] ## Collect measurements of how many customers are in the system
%[text] Count how many customers are in the system at each log entry for each sample run.  There are two ways to do this.  You only have to do one of them.
%[text] ### Option one: Use a for loop.
% EDIT: I changed simulation Wq to include served wait times AND wait times
% for those who reneged
WaitTimeSamples = cell([NumSamples, 1]);

for SampleNum = 1:NumSamples
    q = QSamples{SampleNum};
    
    % Get wait times for those who were served
    % (DepartureTime - ArrivalTime - ServiceTime)
    served_waits = cellfun(@(c) c.BeginServiceTime - c.ArrivalTime, q.Served');
    
    % Get wait times for those who reneged
    reneged_waits = cellfun(@(c) c.DepartureTime - c.ArrivalTime, q.Reneged');
    
    % Combine them into one list
    WaitTimeSamples{SampleNum} = vertcat(served_waits, reneged_waits);
end

% Calculate Simulation pi_s (Fraction Served)
total_served = numel(vertcat(cellfun(@(q) q.Served, QSamples, 'UniformOutput', false)));
total_reneged = numel(vertcat(cellfun(@(q) q.Reneged, QSamples, 'UniformOutput', false)));
total_arrivals = total_served + total_reneged;

pi_s_sim = total_served / total_arrivals;

fprintf("Simulation Fraction Served (pi_s): %.4f\n", pi_s_sim);

TotalWaitList_g = vertcat(WaitTimeSamples{:});
meanWaitTime_g = mean(TotalWaitList_g);

fprintf("Mean waiting time Simulation (Wq): %f\n", meanWaitTime_g);

C = sum(CustomersServed);    

fprintf("The total number of customers served under gamma distribution M/G/1: " + C + " per 8 hours.");
MM1_CC = CC;% This is from Run_ServiceQueueRenege.m
fprintf("The total number of customers served under exponential distribution M/M/1: " + MM1_CC + " per 8 hours.");

fprintf("The difference between the two is: " + abs(C - MM1_CC)   );

% Finding Lq again after accidentally deleting it:
NumWaitingSamples = cell([NumSamples, 1]);

for SampleNum = 1:NumSamples
    q = QSamples{SampleNum};
    % Pull out samples of the number of customers in the queue system. Each
    % sample run of the queue results in a column of samples of customer
    % counts, because tables like q.Log allow easy extraction of whole
    % columns like this.
    NumInSystemSamples{SampleNum} = q.Log.NumWaiting + q.Log.NumInService;
    % now only those waiting in queue
    NumWaitingSamples{SampleNum} = q.Log.NumWaiting;
end

NumWaitingTotal_g = vertcat(NumWaitingSamples{:});
% people just waiting in line

meanNumWaiting_g = mean(NumWaitingTotal_g); 
%This is here because you want the average sometimes instead of all the
%values
fprintf("Mean number waiting Simulation  (L_q): %f\n", meanNumWaiting_g);
%[text] ### Option two: Map a function over the cell array of ServiceQueue objects.
%[text] The `@(q) ...` expression is shorthand for a function that takes a `ServiceQueue` as input, names it `q`, and computes the sum of two columns from its log.  The `cellfun` function applies that function to each item in `QSamples`. The option `UniformOutput=false` tells `cellfun` to produce a cell array rather than a numerical array.
NumInSystemSamples = cellfun( ...
    @(q) q.Log.NumWaiting + q.Log.NumInService, ...
    QSamples, ...
    UniformOutput=false);
%[text] ## Join numbers from all sample runs.
%[text] `vertcat` is short for "vertical concatenate", meaning it joins a bunch of arrays vertically, which in this case results in one tall column.
NumInSystem = vertcat(NumInSystemSamples{:});
%[text] MATLAB-ism: When you pull multiple items from a cell array, the result is a "comma-separated list" rather than some kind of array.  Thus, the above means
%[text] `NumInSystem = vertcat(NumInSystemSamples{1}, NumInSystemSamples{2}, ...)`
%[text] which concatenates all the columns of numbers in NumInSystemSamples into one long column.
%[text] This is roughly equivalent to "splatting" in Python, which looks like `f(*args)`.
%%
%[text] ## Pictures and stats for number of customers in system
%[text] Print out mean number of customers in the system.
meanNumInSystem = mean(NumInSystem);
fprintf("Mean number in system: %f\n", meanNumInSystem);
%[text] Make a figure with one set of axes.
fig = figure();
t = tiledlayout(fig,1,1);
ax = nexttile(t);
%[text] MATLAB-ism: Once you've created a picture, you can use `hold` to cause further plotting functions to work with the same picture rather than create a new one.
hold(ax, "on");
%[text] Start with a histogram.  The result is an empirical PDF, that is, the area of the bar at horizontal index n is proportional to the fraction of samples for which there were n customers in the system.  The data for this histogram is counts of customers, which must all be whole numbers.  The option `BinMethod="integers"` means to use bins $(-0.5, 0.5), (0.5, 1.5), \\dots$ so that the height of the first bar is proportional to the count of 0s in the data, the height of the second bar is proportional to the count of 1s, etc. MATLAB can choose bins automatically, but since we know the data consists of whole numbers, it makes sense to specify this option so we get consistent results.
h = histogram(ax, NumInSystem, Normalization="probability", BinMethod="integers");
%[text] Plot $(0, P\_0), (1, P\_1), \\dots$.  If all goes well, these dots should land close to the tops of the bars of the histogram.
plot(ax, 0:nMax, P, 'o', MarkerEdgeColor='k', MarkerFaceColor='r');
%[text] Add titles and labels and such.
title(ax, "Number of customers in the system");
xlabel(ax, "Count");
ylabel(ax, "Probability");
legend(ax, "simulation", "theory");
%[text] Set ranges on the axes. MATLAB's plotting functions do this automatically, but when you need to compare two sets of data, it's a good idea to use the same ranges on the two pictures.  To start, you can let MATLAB choose the ranges automatically, and just know that it might choose very different ranges for different sets of data.  Once you're certain the picture content is correct, choose an x range and a y range that gives good results for all sets of data.  The final choice of ranges is a matter of some trial and error.  You generally have to do these commands *after* calling `plot` and `histogram`.
%[text] This sets the vertical axis to go from $0$ to $0.3$.
ylim(ax, [0, .8]);
%[text] This sets the horizontal axis to go from $-1$ to $21$.  The histogram will use bins $(-0.5, 0.5), (0.5, 1.5), \\dots$ so this leaves some visual breathing room on the left.
xlim(ax, [-1, 8]);
%[text] MATLAB-ism: You have to wait a couple of seconds for those settings to take effect or `exportgraphics` will screw up the margins.
pause(2);
%[text] Save the picture.
exportgraphics(fig, PictureFolder + filesep + "Number in system histogram.pdf");
exportgraphics(fig, PictureFolder + filesep + "Number in system histogram.svg");
%%
%[text] ## Collect measurements of how long customers spend in the system
%[text] This is a rather different calculation because instead of looking at log entries for each sample `ServiceQueue`, we'll look at the list of served  customers in each sample `ServiceQueue`.
%[text] ### Option one: Use a for loop.
TimeInSystemSamples = cell([NumSamples, 1]);
for SampleNum = 1:NumSamples
    q = QSamples{SampleNum};
    % The next command has many parts.
    %
    % q.Served is a row vector of all customers served in this particular
    % sample.
    % The ' on q.Served' transposes it to a column.
    %
    % The @(c) ... expression below says given a customer c, compute its
    % departure time minus its arrival time, which is how long c spent in
    % the system.
    %
    % cellfun(@(c) ..., q.Served') means to compute the time each customer
    % in q.Served spent in the system, and build a column vector of the
    % results.
    %
    % The column vector is stored in TimeInSystemSamples{SampleNum}.
    TimeInSystemSamples{SampleNum} = ...
        cellfun(@(c) c.DepartureTime - c.ArrivalTime, q.Served');
end

%[text] ### Option two: Use `cellfun` twice.
%[text] The outer call to `cellfun` means do something to each `ServiceQueue` object in `QSamples`.  The "something" it does is to look at each customer in the `ServiceQueue` object's list `q.Served` and compute the time it spent in the system.
TimeInSystemSamples = cellfun( ...
    @(q) cellfun(@(c) c.DepartureTime - c.ArrivalTime, q.Served'), ...
    QSamples, ...
    UniformOutput=false);
%[text] ### Join them all into one big column.
TimeInSystem = vertcat(TimeInSystemSamples{:});
%%
%[text] ## Pictures and stats for time customers spend in the system
%[text] Print out mean time spent in the system.
meanTimeInSystem = mean(TimeInSystem);
fprintf("Mean time in system: %f\n", meanTimeInSystem);
%[text] Make a figure with one set of axes.
fig = figure();
t = tiledlayout(fig,1,1);
ax = nexttile(t);
%[text] This time, the data is a list of real numbers, not integers.  The option `BinWidth=...` means to use bins of a particular width, and choose the left-most and right-most edges automatically.  Instead, you could specify the left-most and right-most edges explicitly.  For instance, using `BinEdges=0:0.5:60` means to use bins $(0, 0.5), (0.5, 1.0), \\dots$
h = histogram(ax, TimeInSystem, Normalization="probability", BinWidth=5/60);
%[text] Add titles and labels and such.
title(ax, "Time in the system");
xlabel(ax, "Time");
ylabel(ax, "Probability");
%[text] Set ranges on the axes.
ylim(ax, [0, 0.2]);
xlim(ax, [0, 2.0]);
%[text] Wait for MATLAB to catch up.
pause(2);
%[text] Save the picture.
exportgraphics(fig, PictureFolder + filesep + "Time in system histogram.pdf");
exportgraphics(fig, PictureFolder + filesep + "Time in system histogram.svg");

% Table comparing the simulation results from M/M/1 and M/G/1

fprintf("\n\n************************************************************************\n");
fprintf("**            EXP vs. GAMMA (SIMULATION)        **\n");
fprintf("************************************************************************\n");
fprintf('%-22s %-18s %-18s %-18s\n', 'Data Values', 'Exp', 'Gamma', '% Change');

L_change  = ((meanNumInSystem - meanNumInSystemSamples) / meanNumInSystemSamples) * 100;
Lq_change = ((meanNumWaiting_g - meanNumWaiting) / meanNumWaiting) * 100;
W_change  = ((meanTimeInSystem - meanTimeInSystemSamples) / meanTimeInSystemSamples) * 100;
Wq_change = ((meanWaitTime_g - meanWaitTime) / meanWaitTime) * 100;

% Printing Rows
fprintf('%-22s %-18.4f %-18.4f %-18.4f\n', 'Avg L', meanNumInSystemSamples, meanNumInSystem, L_change);
fprintf('%-22s %-18.4f %-18.4f %-18.4f\n', 'Avg Lq', meanNumWaiting, meanNumWaiting_g, Lq_change);
fprintf('%-22s %-18.4f %-18.4f %-18.4f\n', 'Avg W', meanTimeInSystemSamples, meanTimeInSystem, W_change);
fprintf('%-22s %-18.4f %-18.4f %-18.4f\n', 'Avg Wq', meanWaitTime, meanWaitTime_g, Wq_change);

% Throughput Check
Served_change = ((C - MM1_CC) / MM1_CC) * 100;
fprintf('%-22s %-18.4f %-18.4f %-18.4f\n', 'Total Served', MM1_CC, C, Served_change);

fprintf('\n ***** Note on Table Results *****\n')
fprintf('The Error Percent column represents the percent difference between the simulation\n')
fprintf('results from the M/M/1 Reneging and the M/G/1 extension. The high values for W and Wq\n')
fprintf('reflect the systems sensitivity to the Gamma dist reduced variance and a grace period\n')
fprintf('in customer patience.')

%[text] ## Other Pictures and Stats:
% Calculate counts for every sample
count_served = cellfun(@(q) numel(q.Served), QSamples);
count_reneged = cellfun(@(q) numel(q.Reneged), QSamples);

% Calculate Averages
avg_served = mean(count_served);
avg_reneged = mean(count_reneged);

% Average fraction of customers that renege
avg_frac_renege = avg_reneged / (avg_served + avg_reneged);
fprintf('\n ********** Simulation Reneging Totals ********** \n');
fprintf('Average count served: %.2f customers\n', avg_served);
fprintf('Average count reneged: %.2f customers\n', avg_reneged);
fprintf('Average fraction reneged: %.4f\n', avg_frac_renege);
fprintf('Average fraction served: %.4f\n', (1- avg_frac_renege));

%[text] ## Histogram for the average served
figServed = figure();
t1 = tiledlayout(figServed, 1, 1);
axServed = nexttile(t1);

% Generate Histogram using count_served data
h1 = histogram(axServed, count_served, Normalization="probability", BinMethod="integers");
title(axServed, "Customers Served Per Shift");
xlabel(axServed, "Count");
ylabel(axServed, "Probability");

% Set the limits to match the expected range
xlim(axServed, [0, 25]);
ylim(axServed, [0, 0.3]);

% Wait for MATLAB to catch up
pause(2);
exportgraphics(fig, PictureFolder + filesep + "Served Per Shift.pdf");
exportgraphics(fig, PictureFolder + filesep + "Served Per Shift.svg");

%[text] ## Histogram for Customers Reneged
figReneged = figure();
t2 = tiledlayout(figReneged, 1, 1);
axReneged = nexttile(t2);

% Generate Histogram using the count_reneged data
h2 = histogram(axReneged, count_reneged, Normalization="probability", BinMethod="integers");
title(axReneged, "Customers Reneged Per Shift");
xlabel(axReneged, "Count");
ylabel(axReneged, "Probability");
xlim(axReneged, [0, 5]);
ylim(axReneged, [0, 1]);

% Wait for MATLAB to catch up
pause(2);
exportgraphics(fig, PictureFolder + filesep + "Reneged Per Shift.pdf");
exportgraphics(fig, PictureFolder + filesep + "Reneged Per Shift.svg");

%[text] ## Histogram for Wait Time in Queue
figWq = figure();
tWq = tiledlayout(figWq, 1, 1);
axWq = nexttile(tWq);
hWq = histogram(axWq, ExpectedWaitingTime, Normalization="probability", BinWidth=5/60);
title(axWq, "Customer Wait Time in Queue");
xlabel(axWq, "Time (Hours)");
ylabel(axWq, "Probability");
xlim(axWq, [0, .6]);
ylim(axWq, [0, 1]);

% Wait for MATLAB to catch up
pause(2);
exportgraphics(fig, PictureFolder + filesep + "Customer Waiting Time.pdf");
exportgraphics(fig, PictureFolder + filesep + "Customer Waiting Time.svg");

%[text] ## Histogram for Service Time
figService = figure();
tServ = tiledlayout(figService, 1, 1);
axServ = nexttile(tServ);
hServ = histogram(axServ, ExpectedServiceTime, Normalization="probability", BinWidth=5/60);
title(axServ, "Customer Service Time");
xlabel(axServ, "Time (Hours)");
ylabel(axServ, "Probability");
xlim(axServ, [0, 1]);
ylim(axServ, [0, .4]);

% Wait for MATLAB to catch up
pause(2);
exportgraphics(fig, PictureFolder + filesep + "Service Time.pdf");
exportgraphics(fig, PictureFolder + filesep + "Service Waiting Time.svg");

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":37.2}
%---
