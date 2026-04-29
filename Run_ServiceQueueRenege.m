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
%[text] renege rate : theta = a :   15 per hour is 15/60 = 4
lambda = 2;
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
%[text] ## Numbers from theory for M/M/1 queue
%[text] Compute `P(1+n)` = $P\_n$ = probability of finding the system in state $n$ in the long term. Note that this calculation assumes $s=1$.
%[text] These are from 543 - 544 of the textbook.
%[text] 
%[text] $&dollar&;P\_{n} = P\_{0} \\prod\_{j=1}^{n} \\frac{\\lambda}{\\mu + (j-1)\\theta}&dollar&;$
%[text] $&dollar&;L = \\sum ^\\infty \_{n=0} n P\_n&dollar&;$
%[text] $&dollar&;\\lambda\_a = \\sum ^\\infty \_{n=0} \\lambda\_n P\_n&dollar&;$
%[text] $&dollar&;W=\\frac{  \\sum ^\\infty \_{n=0} n P\_n      }{     \\sum ^\\infty \_{n=0} \\lambda\_n P\_n       }=\\frac{  L      }{      \\lambda\_a       } &dollar&;$
%[text] $&dollar&;a\_n =\\frac{ \\lambda\_n P\_n     }{      \\lambda\_a       } &dollar&;$
%[text] $&dollar&;\\pi\_s =\\frac{ (\\mu(1-P\_0))}{\\lambda}&dollar&;$
%[text] $&dollar&;L\_{q} = \\lambda W\_{q}&dollar&;$
%[text] $&dollar&;W\_{q} = W - \\frac{1}{\\mu}&dollar&;$
%[text] 
%[text] In this problem, $&dollar&;   \\lambda\_a   =\\lambda\_n =\\lambda  =2 &dollar&;$, since the arrival process is constant, so, we can update our formulas.
%[text] $&dollar&;P\_{n} = P\_{0} \\prod\_{j=1}^{n} \\frac{\\lambda}{\\mu + (j-1)\\theta}&dollar&;$
%[text] $&dollar&;L = \\sum ^\\infty \_{n=0} n P\_n&dollar&;$
%[text] $&dollar&;\\lambda\_a =\\lambda = 2&dollar&;$
%[text] $&dollar&;W =\\frac{  L      }{    2     } &dollar&;$
%[text] $&dollar&;a\_n =\\frac{2 P\_n     }{     2       } =P\_n   &dollar&;$
%[text] $&dollar&;\\pi\_s =\\frac{ ((1-P\_0))}{(15)(2)} =\\frac{ ((1-P\_0))}{30 }&dollar&;$
%[text] 

PP0 = 1./(hypergeom(1, mu/theta, lambda/theta) );

% theoretical calculations for 3.2
nMax = 5;
PP = zeros(1, nMax + 1);
PP(1) = PP0;

% this is the Pn array filling professor recommended in 3.2
for n = 1:nMax
    % formula from PDF: Pn = P(n-1) * [lambda / (mu + (n-1)*theta)]
    PP(n+1) = PP(n) * (lambda / (mu+(n-1)*theta));
end
disp(PP)

% this is to find L, done after the loop to get full distribution
states = 0:nMax;
LL = sum(states .* PP); 

% now the pi_s calculation
pi_s = (mu * (1 - PP(1))) / lambda;

% this finds W, lambda_a is the arrival rate with reneging
lambda_a = lambda * pi_s; 
WW = LL / lambda_a;

% this is for Lq and Wq
LLq = sum((0:nMax-1) .* PP(2:end)); % Lq is the sum of (n-1)*Pn for n=1 to nMax
WWq = WW - (1/mu);

fprintf('--- Reneging Theory Results ---\n');
fprintf('L: %.4f customers\n', LL);
fprintf('W: %.4f hours (%.2f mins)\n', WW, WW * 60);
fprintf('Lq: %.4f customers\n', LLq);
fprintf('Wq: %.4f hours (%.2f mins)\n', WWq, WWq * 60);
fprintf('Fraction Served (pi_s): %.4f\n', pi_s);



% I am using the double naming so WW instead of W
% This is because I want to call variables W in the next file where these
% will be used. This is just for the sake of planning for the future


save('RenegeTheoreticalResults.mat', "PP");
save('RenegeTheoreticalResults.mat', "LL");
save('RenegeTheoreticalResults.mat', "WW");
save('RenegeTheoreticalResults.mat', "WWq");
save('RenegeTheoreticalResults.mat', "LLq");





%comparing theoretical and simulation values
    fprintf("*****************************************************************************");   
     fprintf("**                                                                         **");
     fprintf("**            Comparing Theoretical P_n s with and without Reneging            **");
     fprintf("**                                                                         **");
     fprintf("*****************************************************************************");


% Header with fixed spacing
fprintf('%-18s %-18s %-18s %-18s\n', 'n', 'with', 'without', 'Error Percent');

%These are the theoretical values from section 2
load('BaselineTheoreticalResults.mat');

% Data rows using fixed-width floats
for n=1:6
    j = n-1;
    Error_Percentage =  (abs(P(n) - PP(n))./P(n))*100;              
    fprintf('%-18d %-18.4f %-18.4f %-18.4f\n', j, PP(n), P(n), Error_Percentage);
end

fprintf("Using reneging in the system relieves some of the pressure of \n" + ...
    "people waiting in line. In the baseline M/M/1 queue, the only way for\n" + ...
    " the system state to decrease was if the doctor finished a service. \n" + ...
    "Reneging allows for the system state to decrease because the customer\n" + ...
    " simply loses patience and leaves.\n" + ...
    " This causes a change in the probability distribution. P0\n" + ...
    " increases (doctor is more likely to be empty) and high n states \n" + ...
    " decrease significantly because it is a lot harder for the line to reach\n" + ...
    " that length when people are leaving at an increasing rate. The system\n" + ...
    " becomes more efficient, but at the cost of customers leaving the office.\n")
%%
%[text] ## Run simulation samples
%[text] This is the most time consuming calculation in the script, so let's put it in its own section.  That way, we can run it once, and more easily run the faster calculations multiple times as we add features to this script.
%[text] Reset the random number generator.  This causes MATLAB to use the same sequence of pseudo-random numbers each time you run the script, which means the results come out exactly the same.  This is a good idea for testing purposes.  Under other circumstances, you probably want the random numbers to be truly unpredictable and you wouldn't do this.
rng("default");
%[text] We'll store our queue simulation objects in this list.
QSamples = cell([NumSamples, 1]);
%[text] The statistics come out weird if the log interval is too short, because the log entries are not independent enough.  So the log interval should be long enough for several arrival and departure events happen.
for SampleNum = 1:NumSamples
    fprintf("Working on sample %d\n", SampleNum); %EDIT line below
    q = ServiceQueueRenege( ...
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
NumInSystemSamples = cell([NumSamples, 1]);

NumWaitingSamples = cell([NumSamples, 1]); % new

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

NumWaitingTotal = vertcat(NumWaitingSamples{:});
% people just waiting in line

meanNumWaiting = mean(NumWaitingTotal); 
%This is here because you want the average sometimes instead of all the
%values
fprintf("Mean number waiting Simulation  (L_q): %f\n", meanNumWaiting);

NumInSystemSamplesTotal = vertcat(NumInSystemSamples{:});
meanNumInSystemSamples = mean(NumInSystemSamplesTotal); 
fprintf("Mean of customers in system Simulation  (L): %f\n", meanNumInSystemSamples);


WaitingTimeInSystemSamples = cell([NumSamples, 1]);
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
    WaitingTimeInSystemSamples{SampleNum} = ...
        cellfun(@(c) c.BeginServiceTime - c.ArrivalTime , q.Served');
end

% EDIT - I am making an edit here to include reneging along with q.served
% to match the theory for Wq, our error percentage is too high and this is
% probably why
ServedWaitTimes = cellfun(@(q) ... % wait times for already served people
    cellfun(@(c) c.BeginServiceTime - c.ArrivalTime, q.Served'), ...
    QSamples, 'UniformOutput', false);

RenegedWaitTimes = cellfun(@(q) ... % wait times for reneged
    cellfun(@(c) c.DepartureTime - c.ArrivalTime, q.Reneged'), ...
    QSamples, 'UniformOutput', false);

ExpectedWaitingTime = [vertcat(ServedWaitTimes{:}); vertcat(RenegedWaitTimes{:})]; %combine
meanWaitTime = mean(ExpectedWaitingTime); % take average of everything
%the average time customers spend waiting in the queue
fprintf("Mean waiting time Simulation (W_q): %f\n", meanWaitTime);

% EDIT end

TotalTimeInSystemSamples = cell([NumSamples, 1]);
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
    TotalTimeInSystemSamples{SampleNum} = ...
        cellfun(@(c) c.BeginServiceTime - c.ArrivalTime , q.Served');
end
TotalTimeInSystemSamples = cellfun( ...
    @(q) cellfun(@(c) c.DepartureTime - c.ArrivalTime , q.Served'), ...
    QSamples, ...
    UniformOutput=false);
TimeInSystemSamples= vertcat(TotalTimeInSystemSamples{:});
meanTimeInSystemSamples = mean(TimeInSystemSamples);
%the average total time customers spend in the system
fprintf("Mean expected time customers spend in the system Simulation (W): %f\n", meanTimeInSystemSamples);



ServiceTimeInSystemSamples = cell([NumSamples, 1]);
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
    ServiceTimeInSystemSamples{SampleNum} = ...
        cellfun(@(c) c.BeginServiceTime - c.ArrivalTime , q.Served');
end
ServiceTimeInSystemSamples = cellfun( ...
    @(q) cellfun(@(c) c.DepartureTime - c.BeginServiceTime , q.Served'), ...
    QSamples, ...
    UniformOutput=false);
ExpectedServiceTime = vertcat(ServiceTimeInSystemSamples{:});
meanServiceTime = mean(ExpectedServiceTime);
%the average time customers spend being served
fprintf("Mean service time  Simulation: %f\n", meanServiceTime);



%I borrowed this snip from Savannah.
CountServed = cell([NumSamples,1]);
for SampleNum = 1:NumSamples
     q = QSamples{SampleNum};
     CountServed{SampleNum} = numel(q.Served);
end
CustomersServed = vertcat(CountServed{:});

CC = sum(CustomersServed);    

fprintf("The total number of customers served: " + CC + " per 8 hours.");

save('RenegeTheoreticalResults.mat', "CC");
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
ylim(ax, [0, 0.8]);
%[text] This sets the horizontal axis to go from $-1$ to $21$.  The histogram will use bins $(-0.5, 0.5), (0.5, 1.5), \\dots$ so this leaves some visual breathing room on the left.
xlim(ax, [-1, 10]);
%[text] MATLAB-ism: You have to wait a couple of seconds for those settings to take effect or `exportgraphics` will screw up the margins.
pause(2);
%[text] Save the picture.
exportgraphics(fig, PictureFolder + filesep + "Number in system histogram.pdf");
exportgraphics(fig, PictureFolder + filesep + "Number in system histogram.svg");
%[text] ## How well do the results agree?
%[text] The theoretical values for L, L\_q, W, and W\_q agree with the simulation data within a low error margin, except for Wq. Wq simulation calculations were adjusted to account for reneging like the theory and the error percentage was able to be cut in half with that implementation. Wq error for an 8 hour shift is now around 35%, which is still high, but reflects the limitations of a short runtime model with one server. The histograms for P\_n show that the simulation slightly underestimates higher state probabilities due to the 8 hour warm-up period, but the overall distribution shape is consistent with theory. The pi\_s theory and simulation only differ by around 2%, which shows the high level accuracy of the simulation data to the theory data.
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
%[text] ## Histograms and averages for served count, reneged count, wait time in queue, and service time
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

% Histogram for the average served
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

% Customers Reneged
figReneged = figure();
t2 = tiledlayout(figReneged, 1, 1);
axReneged = nexttile(t2);

% Generate Histogram using the count_reneged data
h2 = histogram(axReneged, count_reneged, Normalization="probability", BinMethod="integers");

title(axReneged, "Customers Reneged Per Shift");
xlabel(axReneged, "Count");
ylabel(axReneged, "Probability");

xlim(axReneged, [0, 15]);
ylim(axReneged, [0, 0.3]);

% Wait for MATLAB to catch up
pause(2);

exportgraphics(fig, PictureFolder + filesep + "Reneged Per Shift.pdf");
exportgraphics(fig, PictureFolder + filesep + "Reneged Per Shift.svg");

% Histogram for Wait Time in Queue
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

% Histogram for Service Time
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
%%
%comparing theoretical and simulation values
    fprintf("*****************************************************************************");   
     fprintf("**                                                                         **");
     fprintf("**              Comparing Theoretical and Simulation Values                **");
     fprintf("**                                                                         **");
     fprintf("*****************************************************************************");


fprintf('%-18s %-18s %-18s %-18s\n', 'Data Type', 'Theoretical', 'Simulation', 'Error Percent');

    Error_Percentage_1 =  (abs(LL - meanNumInSystemSamples)./LL)*100;              

    fprintf('%-18s %-18.4f %-18.4f %-18.4f\n', "L", LL, meanNumInSystemSamples, Error_Percentage_1);

    Error_Percentage_2 =  (abs(WW - meanTimeInSystemSamples)./WW)*100;              

    fprintf('%-18s %-18.4f %-18.4f %-18.4f\n', "W", WW, meanTimeInSystemSamples, Error_Percentage_2);

    Error_Percentage_3 =  (abs(LLq - meanNumWaiting)./LLq)*100;              

    fprintf('%-18s %-18.4f %-18.4f %-18.4f\n', "Lq", LLq, meanNumWaiting, Error_Percentage_3);
   
    Error_Percentage_4 =  (abs(WWq - meanWaitTime)./WWq)*100;              

    fprintf('%-18s %-18.4f %-18.4f %-18.4f\n', "Wq", WWq, meanWaitTime, Error_Percentage_4);

    Error_Percentage_5 =  (abs(pi_s - (1- avg_frac_renege))./pi_s)*100;              

    fprintf('%-18s %-18.4f %-18.4f %-18.4f\n', "pi_s", pi_s, (1- avg_frac_renege), Error_Percentage_5);

    % section 4.6 analysis:

fprintf('\nThe higher error percentage for Wq was mitigated as best as possible for\n')
fprintf('this model. Simulation calculations were adjusted to account for renege\n')
fprintf('times to match theory, but the low 8 hour shift times are making the\n')
fprintf('error remain elevated. At 100 hour shifts, L and Lq errors go below 1 percent which\n')
fprintf('shows near-perfect alignment to theory calculations, but Wq remains\n')
fprintf('around 28 percent. It takes a lot longer for wait times to match theory,\n')
fprintf('so it would probably take 500 or more hour shifts to reach a lower error\n')
fprintf('percentage for Wq. The error in Wq shows a limitation of the model to have\n')
fprintf(' only a single server and an 8 hour shift. The pi_s comparison shows the high\n')
fprintf('level of accuracy between simulation and theory along with L and Lq.\n')

% section 4.7 analysis with comparison table:

load('BaselineTheoreticalResults.mat'); % pulling baseline values

fprintf('\n**********************************************************\n');
fprintf('**        Comparison: Baseline vs. Reneging         **\n');
fprintf('**********************************************************\n');
fprintf('%-15s %-20s %-20s\n', 'Data Type', 'Baseline', 'Reneging');
fprintf('%-15s %-20.4f %-20.4f\n', 'L', L, meanNumInSystem);
fprintf('%-15s %-20.4f %-20.4f\n', 'Lq', Lq, meanNumWaiting);
fprintf('%-15s %-20.4f %-20.4f\n', 'W', W, meanTimeInSystem);
fprintf('%-15s %-20.4f %-20.4f\n', 'Wq', Wq, meanWaitTime);

fprintf('Adding reneging to this system significantly reduces the congestion in')
fprintf('the office. L and Lq with reneging are fractions compared to what was')
fprintf('seen in baseline. Customer wait times also reduced significantly since')
fprintf('a patience limit was added in. Reneging shows the system is much more')
fprintf('efficient with significantly less customers waiting, but according to')
fprintf('the fraction of people reneging, this business is losing roughly 27 percent')
fprintf('of its customers to make the system more efficient with waiting customers.')

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":38}
%---
