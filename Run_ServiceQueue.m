%[text] # Run samples of the ServiceQueue simulation- Blake and Verity
%[text] Collect statistics and plot histograms along the way.
PictureFolder = "Pictures";
mkdir(PictureFolder); %[output:6d70aeb2]
%%
%[text] ## Set up
%[text] We'll measure time in hours
%[text] Arrival rate: 2 per hour
lambda = 2;
%[text] Service rate: 1 patient treated per 20 minutes, so 3 per hour
mu = 3;
%[text] Number of serving stations
s = 1;
%[text] Run many samples of the queue.
NumSamples = 100;
%[text] Each sample is run up to a maximum time, 8 hours.
MaxTime = 8;
%[text] Make a log entry every so often
LogInterval = 1/60;
%%
%[text] ## Numbers from theory for M/M/1 queue
%[text] Compute `P(1+n)` = $P\_n$ = probability of finding the system in state $n$ in the long term. Note that this calculation assumes $s=1$.
% Find rho
rho = lambda / mu;

% Find P0
%First = (lambda / mu);
%first = sum(terms);
%second =  (lambda / mu) * (1 / (1 - lambda / ( mu)));
%P0 = 1/(first + second);
%fprintf("P(0) = " + P0);
P0 = 1-rho;

% Calculate Pn's
%for n = 1:5
%P(n) = (1./ factorial(n))*((lambda / mu).^n)*(P0); 
%top = ((lambda / mu))*(lambda / (mu));
%bottom = (1- (lambda / (mu))).^2;

%fprintf("The probability that some cashiers are busy but there is no line, P(" + n +") = " + P(n));
%Lq = (top./ bottom)*(P0); 
%fprintf("The number of customers waiting, L_q:"+ Lq);
%L = Lq + (lambda./mu);
%fprintf("The expected number of customers in the system, L:" + L);
%Wq = (Lq./ lambda);
%fprintf("The expected time customers wait before beginning service, W_q:"+ Wq);
%W = (L./ lambda);
%fprintf("The expected time customers spend in the system, including waiting time and service time, W(" +k+"):"+ W(k));
%end
P = zeros(1,6);
P(1) = P0 %[output:6ea344f9]
for n = 1:5
    P(n+1) = P0 * (rho^n);
end

% The other calculations necessary
L  = lambda / (mu-lambda);      % Avg customers in system
Lq = (lambda^2) / (mu * (mu-lambda)); % Avg customers in queue
W  = 1 / (mu-lambda);           % Avg time in system (hours)
Wq = lambda / (mu * (mu-lambda)); % Avg time in queue (hours)

% Display in hours and minutes
fprintf('L: %.4f customers, Lq: %.4f customers\n',L,Lq); %[output:3e036853]
fprintf('W: %.4f hours (%.2f mins)\n',W,W * 60); %[output:9d28cd4c]
fprintf('Wq: %.4f hours (%.2f mins)\n',Wq,Wq * 60); %[output:0c0ace5f]
%%
%[text] ## Run simulation samples
%[text] This is the most time consuming calculation in the script, so let's put it in its own section.  That way, we can run it once, and more easily run the faster calculations multiple times as we add features to this script.
%[text] Reset the random number generator.  This causes MATLAB to use the same sequence of pseudo-random numbers each time you run the script, which means the results come out exactly the same.  This is a good idea for testing purposes.  Under other circumstances, you probably want the random numbers to be truly unpredictable and you wouldn't do this.
rng("default");
%[text] We'll store our queue simulation objects in this list.
QSamples = cell([NumSamples, 1]);
%[text] The statistics come out weird if the log interval is too short, because the log entries are not independent enough.  So the log interval should be long enough for several arrival and departure events happen.
for SampleNum = 1:NumSamples %[output:group:2ab9a6eb]
    if mod(SampleNum, 10) == 0
        fprintf("%d ", SampleNum); %[output:71861fb7]
    end
    if mod(SampleNum, 100) == 0
        fprintf("\n");
    end
    q = ServiceQueue( ...
        ArrivalRate=lambda, ...
        DepartureRate=mu, ...
        NumServers=s, ...
        LogInterval=LogInterval);
    q.schedule_event(Arrival(random(q.InterArrivalDist), Customer(1)));
    run_until(q, MaxTime);
    QSamples{SampleNum} = q;
end %[output:group:2ab9a6eb]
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

NumWaitingTotal = vertcat(NumWaitingSamples{:}); % people just waiting in line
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
fprintf("Mean number in system: %f\n", meanNumInSystem); %[output:4f57d095]
%[text] Make a figure with one set of axes.
fig = figure(); %[output:2d0da416]
t = tiledlayout(fig,1,1); %[output:2d0da416]
ax = nexttile(t); %[output:2d0da416]
%[text] MATLAB-ism: Once you've created a picture, you can use `hold` to cause further plotting functions to work with the same picture rather than create a new one.
hold(ax, "on"); %[output:2d0da416]
%[text] Start with a histogram.  The result is an empirical PDF, that is, the area of the bar at horizontal index n is proportional to the fraction of samples for which there were n customers in the system.  The data for this histogram is counts of customers, which must all be whole numbers.  The option `BinMethod="integers"` means to use bins $(-0.5, 0.5), (0.5, 1.5), \\dots$ so that the height of the first bar is proportional to the count of 0s in the data, the height of the second bar is proportional to the count of 1s, etc. MATLAB can choose bins automatically, but since we know the data consists of whole numbers, it makes sense to specify this option so we get consistent results.
h = histogram(ax, NumInSystem, Normalization="probability", BinMethod="integers"); %[output:2d0da416]
%[text] Plot $(0, P\_0), (1, P\_1), \\dots$.  If all goes well, these dots should land close to the tops of the bars of the histogram.
plot(ax, 0:5, P, 'o', MarkerEdgeColor='k', MarkerFaceColor='r'); %[output:2d0da416]
%[text] Add titles and labels and such.
title(ax, "Number of customers in the system"); %[output:2d0da416]
xlabel(ax, "Count"); %[output:2d0da416]
ylabel(ax, "Probability"); %[output:2d0da416]
legend(ax, "simulation", "theory"); %[output:2d0da416]
%[text] Set ranges on the axes. MATLAB's plotting functions do this automatically, but when you need to compare two sets of data, it's a good idea to use the same ranges on the two pictures.  To start, you can let MATLAB choose the ranges automatically, and just know that it might choose very different ranges for different sets of data.  Once you're certain the picture content is correct, choose an x range and a y range that gives good results for all sets of data.  The final choice of ranges is a matter of some trial and error.  You generally have to do these commands *after* calling `plot` and `histogram`.
%[text] This sets the vertical axis to go from $0$ to $0.2$.
ylim(ax, [0, 0.5]); %[output:2d0da416]
%[text] This sets the horizontal axis to go from $-1$ to $21$.  The histogram will use bins $(-0.5, 0.5), (0.5, 1.5), \\dots$ so this leaves some visual breathing room on the left.
xlim(ax, [-1, 12]); %[output:2d0da416]
%[text] MATLAB-ism: You have to wait a couple of seconds for those settings to take effect or `exportgraphics` will screw up the margins.
pause(2);
%[text] Save the picture.
exportgraphics(fig, PictureFolder + filesep + "Number in system histogram.pdf"); %[output:2d0da416]
exportgraphics(fig, PictureFolder + filesep + "Number in system histogram.svg"); %[output:2d0da416]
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
fprintf("Mean time in system: %f\n", meanTimeInSystem); %[output:683348db]
%[text] Make a figure with one set of axes.
fig = figure(); %[output:90e6bcea]
t = tiledlayout(fig,1,1); %[output:90e6bcea]
ax = nexttile(t); %[output:90e6bcea]
%[text] This time, the data is a list of real numbers, not integers.  The option `BinWidth=...` means to use bins of a particular width, and choose the left-most and right-most edges automatically.  Instead, you could specify the left-most and right-most edges explicitly.  For instance, using `BinEdges=0:0.5:60` means to use bins $(0, 0.5), (0.5, 1.0), \\dots$
h = histogram(ax, TimeInSystem, Normalization="probability", BinWidth=5/60); %[output:90e6bcea]
%[text] Add titles and labels and such.
title(ax, "Time in the system"); %[output:90e6bcea]
xlabel(ax, "Time"); %[output:90e6bcea]
ylabel(ax, "Probability"); %[output:90e6bcea]
%[text] Set ranges on the axes.
ylim(ax, [0, 0.2]); %[output:90e6bcea]
xlim(ax, [0, 2.0]); %[output:90e6bcea]
%[text] Wait for MATLAB to catch up.
pause(2);
%[text] Save the picture.
exportgraphics(fig, PictureFolder + filesep + "Time in system histogram.pdf"); %[output:90e6bcea]
exportgraphics(fig, PictureFolder + filesep + "Time in system histogram.svg"); %[output:90e6bcea]

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright"}
%---
%[output:6d70aeb2]
%   data: {"dataType":"warning","outputData":{"text":"Warning: Directory already exists."}}
%---
%[output:6ea344f9]
%   data: {"dataType":"matrix","outputData":{"columns":6,"name":"P","rows":1,"type":"double","value":[["0.3333","0","0","0","0","0"]]}}
%---
%[output:3e036853]
%   data: {"dataType":"text","outputData":{"text":"L: 2.0000 customers, Lq: 1.3333 customers\n","truncated":false}}
%---
%[output:9d28cd4c]
%   data: {"dataType":"text","outputData":{"text":"W: 1.0000 hours (60.00 mins)\n","truncated":false}}
%---
%[output:0c0ace5f]
%   data: {"dataType":"text","outputData":{"text":"Wq: 0.6667 hours (40.00 mins)\n","truncated":false}}
%---
%[output:71861fb7]
%   data: {"dataType":"text","outputData":{"text":"10 20 30 40 50 60 70 80 90 100 ","truncated":false}}
%---
%[output:4f57d095]
%   data: {"dataType":"text","outputData":{"text":"Mean number in system: 1.398066\n","truncated":false}}
%---
%[output:2d0da416]
%   data: {"dataType":"image","outputData":{"dataUri":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAewAAAEoCAYAAACaU8LCAAAAAXNSR0IArs4c6QAAIABJREFUeF7tnWtsXtW5558ECDV23CYwWCQdQkrmeL6UngbRpBUKCLWoE1UekNyco0gH51R1RU6Ub56x1FpURaYaBn+z0ki1c4ZUR9bUTSlYgNC0c5SJGBpDiWE+1VUgk6q25YgmkS9cnNTMrF3Wy\/by3nvt+7svvy0h4bzr+nuetf973Tds3br1Y+GBAAQgAAEIQKDQBDYg2IW2D4WDAAQgAAEIOAQQbBwBAhCAAAQgUAICCHYJjEQRIQABCEAAAgg2PgABCEAAAhAoAQEEuwRGoogQgAAEIAABBBsfgAAEIAABCJSAAIJdAiNRRAhAAAIQgACCjQ9AAAIQgAAESkAAwS6BkSgiBCAAAQhAAMHGByAAAQhAAAIlIIBgl8BIFBECEIAABCCAYOMDEIAABCAAgRIQQLBLYCSKCAEIQAACEECw8QEIQAACEIBACQgg2CUwEkWEAAQgAAEIINj4AAQgAAEIQKAEBBDsEhiJIkIAAhCAAAQQbHwAAhCAAAQgUAICCHYJjKSLuHPnThkaGpJt27bJ0tKSDAwMyOTkZKMGTz\/9tOzbt8\/zt6yreeDAATly5IiTzbFjx2R8fDzrLBOlr1npRM6cOSP9\/f2J0kw7sipjR0eHHDp0KO2kC5teVn509OhRefDBB6Wvr08uXLggWeVTFLBmfYtSLsqRjACCnYxfrrHdgq0ynp6eXvMyR7DDmUO\/rDdt2tSIMDY2JsPDw+ESyCHUs88+K52dnetsnEPWTc0iCyHV7WJ2drYWgu1V36YalcxTI4Bgp4Yy+4RMwVY5uoUGwQ5ngyxEIVzO4UPVVbDDEwofEsG+EB4WIQtNAMEutHnWFs5LsN29Bi\/B9vva9vp3t0jMz887w+vq0cPvO3bscIa9dc\/U\/bHgFsFTp05JV1eXtLW1OfHNkQD1b3v27JHBwcFGGHOI3\/37K6+8Ivfff78T1l1fL9OZQ91muubvKo200jTT8WOvOevyr6ysNKYRvGxsfpiFGSFIYktdLtu0gbt+MzMzct999zlRtV8E1dOv2Xl9TLnzeemll6Snp6fhg16+5U7bLIP6TU1\/vPnmm2umcPbv3++MaLj93T3dZNrFbbOgV4jp56a\/uW1pjvJ4+Y+X\/7rj+dVXT\/dEsenrr78ujzzyiFM9Xd+LFy+uabdFnEoq0Ss9clER7MjImhfBnMNWwqn+040mLcH2qqESPp2f\/t0thl4i4k7H\/WL1C+t+CXq96PTL1muu2U\/o3C8bNa8eVbC9XoDmSz3OR5HJWLO8dOlSY52CO4x+KXuVX4dzvzz9yq3LHmRLFcYvvtuOXmXR9Th8+HBDAN318Fp74f49SLD9Wl6QaIQRbOV3+uNS5+H++PLzRfNDyixfUDw3R6\/RFLc\/m+3bzMfdboIEO65N3e3d9JuwHy7Ne2tWK2cEu0T2dDdi1eB1L1g3mnvvvXfdorM4YuJuhO6Xsn5xqAUtBw8edMhpIXGLsFevX6f5xhtvNATJ\/aLV+egXmftlZ3vJq3J4lcnNK878pbtOuqzucpkvUlsPW5VTLxoMSs8tmO4XuztvL+H0enHHsaVm6eau81YvbL2o0Ms3VNm9xMaLm1fTswm25uZnW680g4bEVX2C\/FV95HkJqmYUNDrjVRcdz20XL946rgqnF5ea5TDfB3pxold949hUt21329J+59U2SvQqLW1REewSmc5soMePH28MT7kF3P2ijSPY7peQ1wvG\/fI1BVvhdK8SN1\/Uzz333JohNb+epvp3PWQeZtjNb87Xq\/xh57C9XnJhBUGFC5p28OoVu9MOEomg6QPNSsePY8ugXrwqY9CIjq6D2ZsLY0MVN0iw\/aY3wk5peH20KcH2m9pRfuz+wPSyfVAP0+xh+4X1ak9e9jft4jcdEHYo3V2fIJt6Ddt7fZSV6FVa2qIi2CUyndcXtfvr9\/Lly7J169Y127riCLb7RRD0Za6GEW2CbTZsPXfoXqHtNoF+KUcR7KCXh5cAhBXssKttozAOGrr3mov06kmbAuVV\/7CCHyQWfk0jjGCHraeZh20OW2\/L8vsgCvtB5ecD5r+bc7Zm+rYhYb\/pH7+PD2Vv\/SHuHs3w+xDy+vAL86Fo1iNotMiLFYLdHOFAsJvDPVaufkNgZm\/Gq4dtviC8emBJXvJ+i2eCethBW6m8hCQIWhF62GEYm3Vw95rcQhzWFio9r+HmsPG9OCf9UAkSTfVb1GHkKB9EaQu23xROnAZsfsS4Rx3cQ+CvvvqqfPOb37QuhnR\/rNtG1ZLYFMGOY+1s4iDY2XDNJFU\/wTa\/4r0ar7sn4DffnOQlH2cOO0igogq2W\/j0h0AWc9heNtB52xjffvvtnsP8XosFvWzhZhx2DjvOaEnQGgXl2OYctinAfvPVXvUseg\/bPYdtE0WzLl7TMX5t2LZl0y+eVx5Bc9iqjEGjYkHz\/W7b08PO5BVvTRTBtiIqTgC\/RuseHlT\/H2X1dpxeXdActt9Qt5dwBA0vRhXssKvEVZ5hh8RVWL+VtX7i7OUtXouavMIFrfK2rRRW6XnFjyPYQSzDDNGb\/mjWNWg+O8shcV0OVYeXX37Z82S+oCkUL98OGiWK4pOqbH49Zl1u9+8m06DV++q3H\/3oR567D1Q6NpvSwy6OBiDYxbGFtSRBgm1u+XIfW2o2dPcCtbQFW1UizD5sc1TAnAuMKtganrkwx2v4NYpgmy9S84PI72Xqx9grPVNs1d\/mgiWv4VMtIF7zqElGS3SdzI8Vv5P1\/Ia4vQTGtvgsC8E2hTOqYHvZQ\/1b2NPxwu5H99sF4H4xeM2Jm3bxqq9eQR7Hpgi29dWcW4DCC7bZ6MM0Eq9ekW0laW7EyQgCEICAB4GoH5JArB+BQgu2Euvu7u7GnJn5t5e59Nfl+fPnC3eZQ\/3cixpDAAI2AmanhM6FjVh9fy+sYGvhXVxcXHPBheo9q8fvBiM9rDQxMVGoyxzq62LUHAIQCCJgm7uGHgQ0gcIKtp\/wKudW51SbV0vqCqlhJXXW8JNPPrnm6klMDgEIQAACECgzgcIKthLe3t5eGRkZWXO3sm1YPOpZ0WU2HmWHAAQgAIH6EKicYKshczWcrveK6qF1ZVL3KUn1MTE1hQAEIACBKhConGB7GUWvvlTbjYaHh9cFueOOO0T9p5+5uTlR\/\/FAAAIQgAAEikKgFoKt58PPnTu3buW4Emo1H7579+6GTUZHR+XEiRNFsRHlgAAEIAABCEhhBTvuojMvmwYJthJqNXyubobSvWp62LQMCEAAAhAoGoHCCnacbV1+cfwWsCljaME+cuSIqB44DwQgAAEIQKCIBAor2AqW3p\/ovkjdfZCKF1Azju5dz8zMeO7dRrCL6JaUCQIQgAAETAKFFmy3aOuCm0eTeh2k4nV2tt9BKwg2jQICEIAABMpAoPCCnTVEBDtrwqQPAQhAAAJpEECwP1l0xhx2Gu5EGhCAAAQgkBUBBBvBzsq3SBcCEIAABFIkgGAj2Cm6E0lBAAIQgEBWBBBsBDsr3yJdCEAAAhBIkQCCjWCn6E4kBQEIQAACWRFAsBHsrHyLdCEAAQhAIEUCCDaCnaI7kRQE8iNgXtqTX87kVBQCdTtGGsFGsIvS9igHBEIT8Lq0J3RkAlaGgDpO2n0PRGUq5lMRBBvBrrqPU78KEvC6tKeC1aRKAQS+\/OUvy3e\/+12p0xkaCDaCzUsBAqUjwAmFpTNZ6gWuow8g2Ah26g2JBCGQNQG\/l3VV5rXrNjcbx18Q7DjUSh6njkYvuckoPgQ8r8Wt0rx23eZm47h0Hd\/d9LDpYcdpK8SBQFMJeL2s9b8988JbMn\/1\/aaWL0nm99x1qzz2QGet5mbj8EKw41AreZw6Gr3kJqP4EPDsYeu23HfyNXn74p9LS+lLO26VoZ6vRRJsr2uG0wCwZ88eZxX2xMSEDA8PW5N8+umnpaOjQ\/R1xlmVSxWkju9uetj0sK2NkAAQKBqBoB52HQU7K\/skFeysyoVgZ0m2wGnX8SutwOagaBAIRaCOgq16r\/v27XP4rKysyLFjx2R8fNz5292TVf+\/sLAg27dvl23btjXC7t+\/Xzo7O53wZ86ckf7+\/nVx1T8cOHBAent7ZWRkRC5evLimh71z504ZGhpy0tWPTstdvtnZWenr65Mf\/vCHTjDd43aHWVpakoGBAZmcnGyU48MPP5S7775b2tranH8bGxvz7dnX8d1ND5sedqgXJIEgUCQCdRPso0ePSldXV0PgzL9NwVbCqgVd\/aaEWgtrUNwgwX7xxRcdsV5cXFwjwHv37m3kFTQkrn5TdtMibf6tyukut\/m76X8IdpFaZE5lqaPRc0JLNhDIjEDdBdsEawq2u1drCrQa5n7iiSfk5MmTTg\/dnGcO6mGb+brDqrT8BPv48ePr5sJ1b\/38+fNObz+oHHokwZ1\/Hd\/d9LDpYWf2UiVhCGRFoG6CbQ5Fm0PFNsF+8MEHnSHqCxcuSBqCrXvtyr7u4Xk\/wX755Zcbw+xu8VXpzM\/PI9ghGwqCjWCHdBWCQaA4BOom2G7yWizdQpmXYOu89Rz1fffdt0aIEexs2wiCjWBn62GkDoEMCNRZsBXOoOFkc2hZDYmn0cN+\/fXX1wylm\/PdDIln4OhGkgg2gp29l5EDBFImUDfBNuehzbnjJD3soMVf7lXiSrDde7L1lq9NmzaltujMPfdu1tF0IeawU25UZUiujkYvg10oIwSCCAQJ9s\/+17T8n\/9b3oNTOj53i\/yn\/\/i36w5Occ8bKzbueewkgm3Oj7\/yyivyla98xVmUZm7rUh8OBw8edEyjhuRPnTrlrF5XR6mqhWNKZNXtWeo3tRr88OHDTtiw27oQ7OB2Tw+bHjbKAIHSEfASbM4SL50ZExW4jp0tBBvBTtRoiAyBZhDgtq5mUC9Wngh2seyRS2nqaPRcwJIJBDIkQLvNEG5Jkq6jD9DDpoddkuZJMSHwKYE6vqyx\/1oCdfSBwgu2e5GDudAijAOr+N3d3WvO3XXHq6PRw3AjDASKTIB2W2Tr5FO2OvpAoQXbFFub+Jpu4rXtwAxTR6Pn05zIBQLZEaDdZse2LCnX0QcKK9h6q4H7oHnlSFHuV\/U6EQjBLktzpJwQ8CeQ98t6dXVVPvroI7l27ZrcsLoq10Tk5ptvlpaWllzMpN+Hp0+fdm6vinrtZS6FzDmTvH0g5+p5ZldYwfZzSPMAAT+IOtyrr74qDz30UGZD4morifovz2dubk7UfzwQqCuBPF\/WSqw\/WFiQn62uyrdFZIOIfCwivxCRxzZulE2trXLTTTdlagoEez3ePH0gU+NGSLywgu13yk2YYXEt9moz\/5\/+9KfM5rCbte9T1UudOIRoR\/B0glaKQF4vay3Wc6urssWD4BURuWPjRmn93Ocy5fvLX\/6ycQe1uibzueeec94BMzMzjTuuzfulzQNR9Pnf6gIQ9ej3pL572n1Htnr\/Pvroo064u+66Sy5duiS33HKLc0e2vrwjbOcpKzB5+UBW5Y+TbiUFWx21t2vXLud2mm9961uZCbZ2mGdeeEvmr74fh3\/kOPfcdas89kDnulOQIidEBAiUmEBeL2s1DP7Py8tyIIDVuIh8p7XVGSLP6vHrYS8sLDjvOfW476o2zxpXv7unE92dGnVCmfm3PrHs7Nmzzglmfunpm7ayqndQunn5QDPq5pdn5QTb7JnbeuTa6KOjozI1NeVwCjvkrOP2nXxN3r6Yz1GIX9pxqwz1fA3BLlIroiy5E8jrZa0EceX6dWcY3O9Rw+ObbrxR2tvbM+MQZkjc7Ki4L\/zQPWp9D\/a9997b6NToHre7x7xjx45112G6b+Iyr+jMrOIBCeflA82oWy0E2+srMKxguwEp8T5x4oTVTgi2FREBIJAJgbxe1stXr8qHq6vWOnwm42HxqIL9+OOPy759+9aVW1\/JuX\/\/fuc3fca3+n\/V2enp6ZEnn3xSvATb\/F0NmX\/\/+9937thuxpOXDzSjbqUT7DiLzvQwjro9xutxz9Ho37XR3XPC9LCL5KKUBQLrCeT1sr569apcX10tXQ9bCbaeFvQSVK\/dNjbBdn80fP7zn3eMoobLm\/Xk5QPNqp9XvoUdEk9jW5eqcNgetrphRi3mivLQw45Ci7AQSI9AXi\/rsHPYh1paMt3iFbWHrdbuqFu01I1Zk5OT68C7h8\/DDomrRFS8O++800nvV7\/6VWMBWnqWDZ9SXj4QvkTZhyysYGuxVVe56WvkbOLrhcsWJ4nREezsHZQcIOBFIEm7jUpUDYs3e5V4VMFWdXQvQtPvUy3i6m81qqivxfRadNbb27tmVbiKo0cx33vvPWexW7OGw1VZ8vSBqD6TVfhCC7ZbtDUA9x2w6t9sB6kg2Fm5DulCoHkE8nxZq8NSPlxclH8R8dyH3dLeLhs3bswchurdqnnp6elpOX78uCO4ExMTzkEquvfrHgY3t22Z275s27q8BNtrnVDmFffJIE8faFYdzXwLL9hZg0pidHrYWVuH9CHgTSBJu43DtNknncUpcxZxlGD\/+Mc\/bvpwOD3sLKxbgjSTNHwEuwQGpoiVJJCk3VYSSE6V0geqNHN1uK5qHX2AHnaC6zUR7JzeEmQDAYNAHV\/WzXYCNf2oetjHjh1r6mIzBLvZntDE\/JM0fAS7iYYj61oTSNJuaw2uQpWvow\/Qw6aHXaEmTFXqQsDrhMK61J16\/pWAvsshzpbcsjJEsBHssvou5a4xgWZdvFNj5IWset0uQkKwEexCNkQKBQEbgWZcbWsrE7\/nSyDsqZT5liq73BBsBDs77yJlCEAAAhBIjQCCjWCn5kwkBAEIQAAC2RFAsBHs7LyLlCEAAQhAIDUCCDaCnZozkRAEIAABCGRHAMFGsLPzLlKGAAQgAIHUCCDYCHZqzkRCEIAABCCQHQEEG8HOzrtIGQIQgAAEUiOAYCPYqTkTCUEAAhCAQHYEUhVs9\/2qs7OzTb\/gPAy2JOfRcpZ4GMKEgQAEIACBNAikKti6QPqidf13kcUbwU7DjUgDAhCAAASyJpCJYLsLbYr39PS0HDp0KOt6hU4\/b8G+vnxZlt\/5nXx46R3ZsHRZrotI6xfuk8\/e83CoMn9px60y1PM1qdOB96HAEAgCEIBAxQlkLtian7pLtbOzs4GzKMKdp2Arsb786+NycvmKfFtENojIxyLyCxHpad0i7V\/9e\/lMx92BLodgV7xFUj0IQAACPgQyE2z3fLbKe2VlpXHx+dGjR+XgwYNSBNHOS7C1WM8uX5EtHsa4IiLbWrfI7Y\/8AMGmuUIAAhCAwDoCqQq2KdIqt7GxMRkeHl6XsRoqV2I5MDAgk5OTTTNNXoK9\/O4b8pPf\/lwOBNR0XET+6at\/5wyR+z30sJvmKmQMAQhAoKkEMhFsdUdpf39\/YMXqJtjzvzkuH8y\/4wyD+z1qeLyl427p+PphBLupzYLMIQABCBSPQKqCXbzq2UuUVw\/70vNPyQfLauA7+GmxDIvTw7YR5HcIQAAC1SSAYOd0cMrs80\/JyvIVetjVbEfUCgIQgEDmBFIVbDWH\/cQTT8jJkydlfFzNyK59ijIM7i5VXj3ssHPY3\/viw4FbvOhhZ94myAACEIBAIQkg2Dn1sJX11bA4q8QL2Q4oFAQgAIHCE0gs2Dt37pShoSHZtm1bqMqeOXPGuiAtVEIpBcqrh62K++H8O3LlN8flX0Q892Fv\/cZhubF1a2DN6GGnZHiSgQAEIFAyAokF211f25B4EdnkKdiq\/px0VkQvoEwQgAAEik8gVcHOorr6kBWdtt++bnfeZpygXn3egp2UET3spASJDwEIQKCcBAot2Ep4u7u715yQ5v7bC\/mBAwecc7ZPnTrlHNii\/z579qznUDyCXU7HpdQQgAAE6kYgsWDr080WFhbkpz\/9qXOlZltbmy\/HpaWlUKeb6bnxxcXFNZeFqDPJ1eN3gYj6ffPmzWuu9lSr03ft2uV53SeCXTeXp74QgAAEykkgsWBnVW39ITAxMbHmaFPV6+7q6gol+rpsXiKuf0Ows7Ig6UIAAhCAQJoECivYaii7t7dXRkZG1uzpNofJbTDMIXIzPIJtI8jvEIAABCBQBAKVFWz3RSSzs7Oew+HKAAh2EdyQMkAAAhCAgI1AYsH2uqErKNOwc9hp9bBVWYJOWNOCPTo6KlNTU07R5+bmnP9sj47bd\/I1efvin23BU\/mdVeKpYCQRCEAAAqUjkFiws6pxmoKtPyq8bhHTouuuhxLvEydOWKuGYFsREQACEIAABFIiUFjBTnPRWRjBHhwcbPSq6WGn5F0kAwEIQAACqREorGDH2dblFydo4Rlz2Kn5EglBAAIQgECGBBILdlb7sFWd9Yll+nSzMCvEzThaxFV6ao\/4hQsX1uBEsDP0LpKGAAQgAIHUCCQW7NRK4pOQ7WhSr4NUzDjT09O+B60g2FlbkPQhAAEIQCANAoUX7DQqGZQGgp01YdKHAAQgAIE0CGQi2F5bvYL2QqdRkbhpINhxyREPAhCAAATyJJC6YOvhaPOGLLUXeu\/evY2LPPKsJD3sotCmHBCAAAQgEJdAqoLtt0pbFy7oTO+4FUgajx52UoLEhwAEIACBPAikKthB+51VZYJOHMujsl55INjNIk++EIAABCAQhUCqgk0POwr6eGE5mjQeN2JBAAIQKDuBVAVbwdCHlJw9e1b6+\/sbfJjDTsdVEOx0OJIKBCAAgbIRSCzYWV3+kRdIhsTzIk0+EIAABCCQhEBiwU6SeRHiIthFsAJlgAAEIAABGwEEe\/duZ6vZkSNHRN3mFeXhtq4otAgLAQhAAAJJCCDYCHYS\/yEuBCAAAQjkRCB1wbbNaS8tLcnAwIBMTk7mVMXgbBgSL4QZKAQEIAABCFgIpC7Y7sNRHn\/8ceno6HAu3lCrx3t7e2VkZETGx8cLYxgEuzCmoCAQgAAEIBBAIFXBNg9OUceUPvjgg41rLdXWLi3gRbEKgl0US1AOCEAAAhAIIpCpYKtedU9Pjzz55JPOELj5dxFMU1bBHh0dlampqdwQzs3NifqPBwIQgAAEmkMgVcHWJ52dP3\/eOTRF9bifeOIJOXnypDMMjmAnN7I+OCV5StFSUCvoBwcHEe1o2AgNAQhAIDUCqQq2KpV5Xria056fn3cEXP22a9euxhB5arVIkFBZe9jPvPCWzF99P0HNw0e9565b5bEHOmNtfQufCyEhAAEIQCC3IXGdkXvh2e233+70zNra2qRoK8RVecsq2H0nX5O3L\/45F+\/mONRcMJMJBCAAgUACqfewy8YbwbZbDMG2MyIEBCAAgawJINglPTiFHnbWTYP0IQABCBSLAIKNYFs9kh62FREBIAABCGROIBPB9jrtbHZ2tlCLzTTZOgyJX1++LMvv\/E4+vPSObFi6LNdFpPUL98ln73k4lIMh2KEwEQgCEIBApgRSF2x1WMrBgwflzJkz3Iedgem0eIYdEldiffnXx+Xk8hX5tohsEJGPReQXItLTukXav\/r38pmOuwNLimBnYEiShAAEIBCRQKqCrfdhLy4uOseRmo979fiFCxciFjWb4FXuYWuxnl2+Ils88F0RkW2tW+T2R36AYGfjXqQKAQhAIDUCqQq2eTSpWUpzj3ZqtUiQUJUFe\/ndN+Qnv\/25HAjgo051\/6ev\/p0zRO730MNO4GBEhQAEIJASgVQFmx52SlYJSCbKkPj8b47LB\/PvOMPgfo8aHm\/puFs6vn4Ywc7efOQAAQhAIDaBVAVblUIdP3rkyBE5e\/Ysc9ixzeIfMYpgX3r+KflgWQ18Bz8tlmFxetg2gvwOAQhAIHsCiQXbdv+1WYWinXZW5SHx2eefkpXlK\/Sws29H5AABCEAgcwKJBTvzEmacQZUFO+wc9ve++HDgFi962Bk7IclDAAIQCEGg8IKtt4npuoyNjcnw8HBg1dTitn379jXCTE9Pe65aVwGqLNiqfmpYnFXiIVoCQSAAAQgUnEAmgq3nsTdt2tSo\/srKihw7dsy5ZjPso8S6u7u7Ec\/82ysdJdZ79+5txNFD9jMzM56iXXXBtu3D3vqNw3Jj69ZAk9DDDuuxhIMABCCQHYHUBTvo4BTV6w3TQ1bV9VtxrvZyq8drn7d5H7fGFiT0VRdsxYCTzrJrQKQMAQhAIC8CqQp2mtu6dM94YmJizRC4Et+uri4ZGBiQycnJUJxUj7+3t1dGRkbW9fDrINihIAUEooedlCDxIQABCCQnkKpgp3lwip\/IhhkWN7EEHdiCYNudCMG2MyIEBCAAgawJpCrYafaw0xLssHPYo6OjMjU15fCem5tz\/rM9WuzDnuttSy\/M71H2YYdJL0wYBDsMJcJAAAIQyJZAqoKtiprWHHYagq0\/INrb232H0LXoujEr8T5x4oSVPIJtRUQACEAAAhBIiUDqgq3KlcYq8aSCHUasVVm16A4ODjZ61fSw13oXPeyUWhvJQAACEEhAIBPBTlCeRtQki87CirVbsNVxqufOnYtUdHrYkXARGAIQgAAEEhBIVbC1UJ4+fdp6uImtzHG2dak0o4g1gm2zwl9\/p4cdjhOhIAABCGRJIFXBtq0Sj1oRPR+u926HWSGu9mlv37499LYvVonbrYJg2xkRAgIQgEDWBFIVbL+DS5JUwnY0qfsgFa+5c3feXoe2INh26yDYdkaEgAAEIJA1gVQFWxU26JCSrCsTJ30E204NwbYzIgQEIACBrAmkKthhrtrkes1kJmUfdjJ+xIYABCBQVgKpCnYZIdDDtluNHradESEgAAEIZE0Awd6927nZi21d\/q6GYGfdDEkfAhCAgJ0Ago1gW70EwbYiIgAEIACBzAmkJtjqgg11faZ+wl6jmXkNLRkwJG63AIJtZ0QICEAAAlkTSEWwlVjv3bvXGVoeHx9vHE169uxZ6e\/vz7oOidJHsO34EGw7I0JAAAIQyJpAYsH223utRHzXrl3S19cnFy5cyLoesdNHsO3oEGw7I0JAAAIQyJpAYsFV9tQEAAASEElEQVT2O91MHXjS1dUV+sSxrCvqlz6CbSePYNsZEQICEIBA1gQyFezu7u7GMHnWFYmbPoJtJ4dg2xkRAgIQgEDWBBBsVolbfSyOYK+urspHH30k165dkxtWV+WaiNx8883S0tJizY8AEIAABCCwngCCjWBb24UW7NHRUZmamrKGn5mZkXenp+Vnq6vybRHZICIfi8gvROSxjRtlx65dcuedd1rTCXsvuTUhAkAAAhCoAAEEG8G2urEWbGtAEVFi\/Y\/\/8A8yNTMjWzwiXBGRL2\/fLv\/jX\/\/Vmpy6n3xwcFCUcPNAAAIQqDuB1AS7ra0tFEvOEg+FyTdQM88Sf+aFt2T+6vuBFVh693fy+H8\/JgcCQo3\/\/173j\/7DP8rdX\/50374Z\/J67bpXHHuiMdQJdMsLEhgAEIFBMAokFu5jVCl8qFp3ZWUX5SJj\/zXH5YP4dZxjc71HD4y0dd0vH1w9bP0ziHBlrrxEhIAABCJSPAILNkLjVa6MI9qXnn5IPltXAd\/DT0rpFbn\/kBwi2DRS\/QwACEPiEAIKNYFsbQxTBnn3+KVlZvkIP20qVABCAAASiEUCwEWyrx0QR7OV335Cf\/Pbn1jns733xYfnsPQ\/Tw7bSJwAEIACBvxJAsBFsa1uIItgqMTUsPrt8xXeV+DbLcLhKI87eb2tFCAABCECgxAQQbATb6r5RBfv68mW5\/OvjcnL5yrp92D2tW2TrNw7Lja1bA\/NFsK1mIQAEIFAzAgg2gm11+aiCrRJUor38zu\/kw0vvyIaly3JdRFq\/cF\/gMLi7IAi21SwEgAAEakYAwUawrS4fR7CtiVoCINhJCRIfAhCoGgEEG8G2+jSCbUVEAAhAAAKZE0CwEWyrkyHYVkQEgAAEIJA5AQQbwbY6GYJtRUQACEAAApkTQLARbKuTIdhWRASAAAQgkDkBBBvBtjoZgm1FRAAIQAACmRNAsBFsq5Mh2FZEBIAABCCQOYHCC\/bRo0fl4MGDDRBjY2MyPDwcCszOnTtlaGhITp8+7RuH27rsKBFsOyNCQAACEMiaQKEFW4l1d3e3HDt2TMbHx8X82wbn2Weflc7OTgkSeQTbRvHTY0L7Tr4mb1\/8sz1CCiHYh50CRJKAAAQqRaCwgq17x4uLi3Lo0KEGdCXC6nH\/m2mRPXv2yODgoLS1tTk\/IdjJfLYsPezV1VX56KOP5Nq1a3LD6qpcE5Gbb75ZWlpakgEgNgQgAIECECisYGvRnZiYWDOcrXrZXV1dMjAwIJOTk+sQ6ngLCwvy0ksvSU9Pj5w6dYoh8QTOVgbBVmL9wcKC\/Gx1dd355Y9t3CibWlvlpptuSkCBqBCAAASaS6Cwgn3gwAHp7e2VkZERZzhcP1GGxVUaR44cQbAT+ljRBVuL9dzqqu8NYXds3Citn\/tcQhJEhwAEINA8Agj2J6vER0dHZWpqyrHE3Nyc85\/t0fPfzZjbrUue6oPr3LlzgaZQw+D\/vLxsvYP7O62tzhA5DwQgAIEyEkCwPxFst\/GUeJ84ccJqTwTbiih2gCiLztT0x8r167IhILePRWTTjTdKe3t77DIREQIQgEAzCSDYnwi2WqSme9X0sNe6ZNGHxJevXpUPV1et7egzDItbGREAAhAoLoHCCnbcRWdu1Mxhp+N4RRfsq1evyvXVVXrY6ZibVCAAgYISKKxgJ9nWpVkj2Ol4XdEFO+wc9qGWFrZ4peMSpAIBCDSBQGEFW7HQp5zpfdRRVoir+Ah2Oh5VdMFWtVTD4qwST8fepAIBCBSTQKEF2y3aGp95CErQQSoIdjpO10zBdq\/eD6rNX\/7yF3n3D3+Q\/zozs24f9n\/evl2+8Dd\/IzfccEMoIGHXMIRKjEAQgAAEUiJQeMFOqZ6+yXA0qZ1wMwXbXrpPQ8zMzMhzzz0nr7\/+uszPzMh1EXn00UedkZooj9pG5l6EGCUuYSEAAQhkRQDB5rYuq281U7CfeeEtmb\/6vrWMaQW4565b5bEHOp0Dd2z7v9PKk3QgAAEIhCGAYCPYVj9ppmDneUCMAhFl\/7cVHAEgAAEIpEgAwUawre6EYPsj4sIRq\/sQAAIQSIkAgo1gW10JwfZGxIUjVtchAAQgkCIBBBvBtroTgr0eEReOWN2GABCAQMoEEGwE2+pSCPZ6RGEPa+HCEat7EQACEAhJAMFGsK2ugmCvR8SFI1a3IQAEIJAyAQQbwba6FIK9HhEXjljdhgAQgEDKBBBsBNvqUgj2ekRcOGJ1GwJAAAIpE0CwEWyrSyHY8eewuXDE6l4EgAAEQhJAsBFsq6sg2N6IuHDE6joEgAAEUiSAYCPYVndCsL0R2fZht7S3y8aNG618owbgsJaoxAgPgWoQQLARbKsnI9j+iPIWT9tHwqbWVrnpppusNiUABCBQPgIINoJt9VoE24oolwAc1pILZjKBQGEJINgIttU5EWwrolwCcFhLLpjJBAKFJYBgI9hW56yjYI+OjsrU1JSVTVoB5ubmRP0X9HBYS1q0SQcC5SSAYCPYVs+to2BboaQcQN29PTg4GCjaHNaSMnSSg0DJCCDYCLbVZeso2M+88JbMX33fyiaNAPfcdas89kCnHDlyRJRw+z0c1pIGbdKAQHkJINgIttV76yjYfSdfk7cv\/tnKJo0Amq9NsMPOYXNYSxpWIQ0IFI8Ago1gW70SwbYiShQgrGCrTDisJRFqIkOg1AQQbATb6sAIthVRogBRBNu2Dzurw1oSVZDIEIBAKgQQbATb6kgIthVRogBRBFtllPdhLYkqR2QIQCA1Agg2gm11JgTbiihRAM23iFvJElWMyBCAQKoEEGwE2+pQCLYVUaIAmm+iRGJEDrOVLEayRIEABDIigGAj2FbXQrCtiBIF0HyLuJUsUcWIDAEIpEoAwUawrQ6FYFsRJQrQTL62rWSJKkZkCEAgVQIINoJtdahmCkqe+6EViLrUNepCN6uTEAACEMicQCUFe8+ePc4xj21tbQ7A6elpOXTokCfM3Qi21cnqImJ1FGwWulndnwAQKAyBygm2Fmu1oKa\/v1\/Mv03yCLbdFxFsO6MkIZrJN0m548RloVscasSBwF8JVE6wn376aVEiPDAwIJOTk04ljx49Kl1dXWv+TTsAgm1vCs0UFIbE7faJE4KFbnGoEQcCzSVQOcF+9tlnHaLuIXDdy56YmJDh4eE1xJsl2Lfccovceeed8sc\/\/lHefz\/8JRNlE88y1TPJkHjceibJM8mrI4kfxa1r2fab33HHHbJ\/\/355+eWXrVefJrFFs+PWpZ6Kc9nrWinB3rlzpwwNDcn58+ed4XD9BA2LN0uwb7vtNrn\/\/vvl1Vdflffeey90m03yog2diREwSZ5lqmcS8YxbzyR5xrVn0jzj1rWZ+83jiK56uauRurzn+ZPYNU7cpPUMc5d7nHJlESfJ+z6L8kRNE8H+ZNFZnEapHf2\/vPSHyDc7qV6Kcp7f\/\/73kQT73\/2bFnny238rcfKM6hw6fJI8y1RPVd+4dY1bzyR5xrVn0jzj1lWz\/W\/\/+0+5XV266\/YW6b7v3yZBRVwLAbUuIc4HUTPA6nd2Wbcz1l6wtQGVeMZ5ZpY2yP\/800ZZXIkTO3qczZtE\/v2WVfn9FfKMTs8eA752RnFDNJPt7NKGuMWOHE\/Vc\/OmjyXPPFUhm5HvX236sWxv+zgyp2ZFKPPCx9oLtnIaJdrqPx4IQAACEKg2gTIN4ZuWqJRgq8pFXXRWbdekdhCAAAQgUBUClRPsqNu6qmJI6gEBCEAAAtUmUDnB1ivCZ2ZmnK1dtoNTqm1eagcBCEAAAlUhUDnBVoaJcjRpVQxJPSAAAQhAoNoEKinY1TYZtYMABCAAgToSQLDraHXqDAEIQAACpSOAYOdsMn0a27Zt25ycZ2dnpa+vTy5cuJBzSbLNTp3ffvDgwUYmVa2nSfHAgQOiDmU4derUumNwsyWefeqm7y4tLXmez599SbLNwZxSq6LvaluePn16nZ+abXdsbKy0vuxXT9OXlUeVoZ4IdrZtf03q2kkWFxedBXHm3zkWJdOsdIPXDUDXU2VaxY8TDdP9EihD44\/iBF42VFsot2\/fXinR9mujVfNdZbvOzs51IqXabnd3txw7dkzGx8edi5Pcf0fxmSKE9aqnly+b76wilN2rDAh2jpbxcn7VI+vt7ZWRkRGngVTh8doLX+Wep7aZ2lK4b98+58+qCbbXjXdBl+qU1Y+r3kbN0QO3n\/p1ILzac9HtG1RPv3euqufmzZsL3alAsHP0PPVC37Vr1xqH8LuwJMdi5ZJVFV\/ubnD6JaAuc3nooYcqNyRexpd2HMeusmDrNriwsCAvvfSS9PT0rPFTvzYadD1xHMZZx7HV0y9\/r\/dz1mWNmj6CHZVYgvBeL72qDoubmMo+tBZkdrcN1SUIVZvDdn9UKg56FKGKc9h1GRL3GvHy63mWue2GHdkry3sYwU4gwFGj1lWwqz6H7e6B7Nixo3KC7R5ePHPmTOPq2irOYes2rec+1d\/T09POmpMqPQj2Wmsyh10l706pLnUVbFVvJdp6IUtKOAuRjDmMGPaLvhCFD1kI8\/RAHa2Kpwhq+509e7bSHyYI9qfOr1monTpF\/zCjhx3ypZVGsDoKdpXFWvmEadMqC7a6lrC\/v7\/RFMoyjBil7XotPKryh4l7+2Edh8TLJNbKjxHsKK05Ydi6LTqrulibK1FN96jKUKrfwsiqCrayo7unVcV6en1YVmXRmbsdBn1Al02sEeyEAhw1epVXoJosqi7WfravYg9b1dXrY7OKPU+vHnYVd3J4+WmVtnXp9unXHsso1gh2VMVNGN5cfKWSGxoaEn2QSsLkCxNdvdz37t1byTlrG+SqCrYpztqX29vbK3VwSp3nsJVvm4uvyrxCXNUnaCRB3+hoa9NF+p0h8ZytUfWjSW3DxO5VxjmjzyW7qgq2gld139UOYvpwFbevBflplY4m9aqn+4Aj86VQdFsj2Lm8xskEAhCAAAQgkIwAgp2MH7EhAAEIQAACuRBAsHPBTCYQgAAEIACBZAQQ7GT8iA0BCEAAAhDIhQCCnQtmMoEABCAAAQgkI4BgJ+NHbAhAAAIQgEAuBBDsXDCTCQQgAAEIQCAZAQQ7GT9iQwACEIAABHIhgGDngplMIAABCEAAAskIINjJ+BEbArkR8DpFbnZ2Vvr6+kRdDdjsR53D\/eabb8rw8HCzi0L+EKgkAQS7kmalUlUjoI9TdB\/tqo8Kve2225p+bnuVj2Stmi9Rn\/ISQLDLaztKXhMC5oUM7mqbF8o0q6eNYNfEGalmUwkg2E3FT+YQCCYQRpC\/853viBoaV\/dva8E2h89XVlbW9ML9rlI0Pw7ct3R1dHRIZ2enU2D3JQnmZRFFGqbHvyBQJQIIdpWsSV0qR0ALZpSrAL3u+tVD6mNjY84cc1TBbmtrEx1Xl2lhYaExf04Pu3KuR4UKSADBLqBRKBIENAGv+5ltdNTir82bN69ZjBb2Lna\/Hrb5waA+AHbv3t24CxvBtlmF3yGQnACCnZwhKUAgMwJRBduv56wK6BbZS5cuydDQkCwuLsqhQ4ca5Q8aEu\/v72+EQ7AzMzkJQ8CXAIKNc0CgwASiDokHhU9bsPfu3duYF6eHXWAnomiVIYBgV8aUVKSqBLyGuN11dfeKX3zxRc+ecxY9bAS7qh5HvYpKAMEuqmUoFwQ+IRBmW1d7e3tjPlkJ\/Pbt2xt\/q2TCzmGbi9Pcq8TNIXEEGxeFQL4EEOx8eZMbBGIRCDo4Zdu2bY0V3CrxMKvEdY\/bS3Q3bdq0bkX4uXPnJEiw\/YQ9VmWJBAEIeBJAsHEMCJSEgBZiJaj68dvzbO7Ddu+bdldX9cbde6snJiaku7tbTp065Wz\/CtvDVmnqtPzyKglmigmBwhJAsAtrGgoGAQhAAAIQ+JQAgo03QAACEIAABEpAAMEugZEoIgQgAAEIQADBxgcgAAEIQAACJSCAYJfASBQRAhCAAAQggGDjAxCAAAQgAIESEECwS2AkiggBCEAAAhBAsPEBCEAAAhCAQAkIINglMBJFhAAEIAABCCDY+AAEIAABCECgBAQQ7BIYiSJCAAIQgAAEEGx8AAIQgAAEIFACAgh2CYxEESEAAQhAAAIINj4AAQhAAAIQKAEBBLsERqKIEIAABCAAAQQbH4AABCAAAQiUgACCXQIjUUQIQAACEIDA\/wOfuhKbfL7blAAAAABJRU5ErkJggg==","height":237,"width":394}}
%---
%[output:683348db]
%   data: {"dataType":"text","outputData":{"text":"Mean time in system: 0.643781\n","truncated":false}}
%---
%[output:90e6bcea]
%   data: {"dataType":"image","outputData":{"dataUri":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAewAAAEoCAYAAACaU8LCAAAAAXNSR0IArs4c6QAAIABJREFUeF7tnU9oJ0m9wGsve3hmh8cs7JKs8AwM5OZ748EZZIniUSHvMswhiAnMBFbC3KI5GAYMuURzC7mYETIqOYQcfAH3uOzmIBOEGfUikUj0kIwj+DdBYS4+qncr1q+nf7+urqqu7m\/35wdhN5PqrqrP99v1+XV3dfVr169f\/5fiAwEIQAACEIBAqwm8hrBbHR8aBwEIQAACEMgIIGwSAQIQgAAEICCAAMIWECSaCAEIQAACEEDY5AAEIAABCEBAAAGELSBINBECEIAABCCAsMkBCEAAAhCAgAACCFtAkGgiBCAAAQhAAGGTAxCAAAQgAAEBBBC2gCDRRAhAAAIQgADCJgcgAAEIQAACAgggbAFBookQgAAEIAABhE0OQAACEIAABAQQQNgCgkQTIQABCEAAAgibHIAABCAAAQgIIICwBQSJJkIAAhCAAAQQNjkAAQhAAAIQEEAAYQsIEk2EAAQgAAEIIGxyAAIQgAAEICCAAMIWECSaWJ3A5OSk2tjYUBMTEyM3\/stf\/qJef\/119alPfUrt7u6qzc3N6pVF2uLWrVtqbW1NjY2NRW2L3u\/Dhw\/V48eP1d7enqqrnkgYgneT72\/wDtkBBFpCAGG3JBA0Iy4BhP0xz7t376rFxcXs\/7e2tjov7KL+xs0s9gaB5ggg7ObYU3NCAn0dyBH2XsIsoyoI1EsAYdfLl723hMAwYRddHrb\/7Sc\/+Yn6\/Oc\/f3Vp\/fj4WM3Pz6v19XU1PT2d9e7y8lKtrKyoo6Ojq97mz\/Bfvnx5dYY7DElRW+x260vaX\/3qV6\/aUlSvve8HDx6o2dnZgerOz8+zS+P6b+bS+6c\/\/emrvgxrp91fvcPDw0O1vLxcGt2dnR01NTV1Vc7ev93f\/P5M2+0+5tugd2rfxhjW36WlJXV6epr12eZhYmkaZ7Pe399XMzMzGSO7v3Z\/NEuz71IQFIBABAIIOwJEdtF+Ar7CLurZn\/\/8Z3X9+vWBP9mDvy2i\/Paj7pOPEra+z170GSUNF2EX9SX\/RSAvXdOOvPDy7Ru2XZGE8\/0w2xZ9QbLrsb8AjBL2e++9d\/WlxN7ertfkSBFrXY\/+MQI3+3D94tL+I4QWSiCAsCVEiTYGE\/AVthnQdQPMJDZbEkYstoTystHbGpmMEmyZsO1tzdlm2Zl72SVxu9228MwXi6IzXdNOLTZzXzwfIPsKg5Fa0Rn1qPbZ+88ztfdvf3Eo2l\/Rv9nbm77awjb7tNtsWP3xj3+8ygXOsoMPTXZQgQDCrgCLonIJ+ArbPoMy0rAH6bzQ7MG8iNYowZYJ2z47d70nXyZsu39F9Rddhrb7NeoMM3+GXVS2SOymzqIvKGVn90X9LTrztvtg5GwL27Ae9sWgqI1yjw5aLoUAwpYSKdoZRMBX2LYkR505m7Mv3UjzaFZMYet92WezsYRt969I2MMua7tcEh41U7\/o3rMW9He\/+131rW99K7tPn799MKwt9heBIi5lXzrywrZZF32h0H9H2EGHIxt7EkDYnuDYTBaBVMK2z7Cr3t8sm3TWhLBjiskWp332bF9i\/+CDD9SXv\/zl7H5xfiKfnXH2WbN9WX\/UGXbZJL2yS+d2PGNykXUk0domCSDsJulTdzICqYStZ4oX3dd2GeDbKOyi+9ouZ\/fDZoAbDmUT22w5Drssbdpm32YYdQ9b3xMvup+ev4fNGXayw5KKKhJA2BWBUVwmgZTCHjXb2HeWeOglcTPzWYvyxz\/+sfra1772yopqRV8YRl3WLpslPupSdP7qg82s6D7\/qPvQRZPO7P7qM\/VvfOMbA4+XmSwumiWOsGUe431oNcLuQ5TpY+GKXxpL2XPYVe9hm2exix7tKlv6tI4zbPt+q\/7\/qsI2qZO\/f1wma7NdkWjLJp8Nm3ld9EWoqB3DnpHPf4HI18MlcQaKthPohLDzg0LZwJgfxPTvrgNQ2wNK+yAgkUDX1zeXGBPa3D4C4oWtZX3nzp2rGbT534uQ62\/at2\/ffmVt5bOzs2wVKz4QgEAaAvmz5rKJYWlaRS0QaCcB0cI299cuLi4GRKsv3+lPkXzNNicnJwNLK7qIvp0hpFUQkEug7N613J7RcgjEJyBa2OYy2sHBwcBrEbV89TrAox4LyaPUA8fCwoLa3t7O3mjEBwIQgAAEINAmAqKFPUyyPmfL+jL55z73uUqSb1MgaQsEIAABCHSbAMK2ZgpzD7vbyU7vIAABCEgm0Hthm3va165dG3l2PT4+rvQPHwhAAAIQkEvg+fPnSv9I\/PRa2FVkre+H60vmfCAAAQhAQC6Bp0+fZuv9S5S2aGGHTDpzlbVOSy1qvY6z1CBLPLRu3ryp7t+\/D\/NEwYN3ItBWNTBvjvni4qLS4pb2ES1sn8e6dICqyNoWttQgS0tKmKePmPlSSo6nYw\/zdKxNTdKZixa2DoJZ5cysbuYyQ1w\/p\/3OO+84zwiXHuT0h0V4jXq+wFe+8hX1\/vvvi7x0FU4g7R7gnZa3rg3m6ZlLH8vFC9uWtgl\/0Xt09d\/0QiqjXsygyxQtayo9yOkPC2qEAAQg0D4C0sfyTgi77rSQHuS6+bB\/CEAAAhIISB\/LEbZDlkkPskMXKQIBCECg8wSkj+UI2yFFpQfZoYsUgQAEINB5AtLHcoTtkKLSg+zQRYpAAAIQ6DwB6WM5wnZIUelBdugiRSAAAQh0noD0sRxhO6So9CA7dJEiEIAABDpPQPpYjrAdUlR6kB26SBEIQAACnScgfSxH2A4pKj3IDl2kCAQgAIHOE5A+liNshxSVHmSHLlIEAhCAQOcJSB\/LEbZDikoPskMXKQIBCECg8wSkj+UI2yFFpQfZoYsUgQAEINB5AtLHcoTtkKLSg+zQRYpAAAIQ6DwB6WM5wnZIUelBdugiRSAAAQh0noD0sRxhO6So9CA7dJEiEIAABDpPQPpYjrAdUlR6kB26SBEIQAACnScgfSxH2A4pKj3IDl2kCAQgAIHOE5A+liNshxSVHmSHLlIEAhCAQOcJSB\/LEbZDikoPskMXKQIBCECg8wSkj+UI2yFFpQfZoYsUgQAEINB5AtLHcoTtkKLSg+zQRYpAAAIQ6DwB6WM5wnZIUelBdugiRSAAAQh0noD0sRxhO6So9CA7dJEiEIAABDpPQPpYjrAdUlR6kB26SBEIQAACnScgfSxH2A4pKj3IDl2kCAQgAIHOE5A+liNshxSVHmSHLlIEAhCAQOcJSB\/LEbZDikoPskMXKQIBCECg8wSkj+UI2yFFpQfZoYsUgQAEINB5AtLHcoTtkKLSg+zQRYpAAAIQ6DwB6WM5wnZIUelBdugiRSAAAQh0noD0sRxhO6So9CA7dJEiEIAABDpPQPpYjrAdUlR6kB26SBEIQAACnScgfSxH2A4pKj3IDl2kCAQgAIHOE5A+liNshxSVHmSHLlIEAhCAQOcJSB\/LEbZDikoPskMXKQIBCECg8wSkj+UI2yFFpQfZoYsUgQAEINB5AtLHcoTtkKLSg+zQRYpAAAIQ6DwB6WM5wnZIUelBdugiRSAAAQh0noD0sRxhO6So9CA7dJEiEIAABDpPQPpY3nph37p1S62tramxsbEsmY6Pj9X8\/LxzYu3s7KgXL16o5eXlgW30v09NTQ382\/n5uVpaWlKnp6cD\/y49yM6wKAgBCECgwwSkj+WtFraR9dOnTzPh5n8vy6v19XU1PT2tDg8PB4Q9OTmpNjY21MnJySsiL9qn9CCXceLvEIAABPpAQPpY3mpha+FqwCsrK+ro6CjLpwcPHqiZmZmBf8snmhHyxMRE9qe8sI34Dw4O1ObmZmmeSg9yaQcpAAEIQKAHBKSP5a0Wtr5srT\/2JfAy2RpZX7t2TW1vb6uFhQVlztBNPt69e1fNzc2p1dXVqy8Co3JVepB7cBzSRQhAAAKlBKSP5a0V9rDL1lUuiw8ray6V29Eddv9al5Ee5NIspgAEIACBHhCQPpb3Utj6zF1\/Idja2lJ7e3vZ\/+t72vrDpLMeHLV0EQIQ6CUBhF1T2Os8wy5qsr5Mvri4qPb391+5r22C\/OjRI\/Xs2bNs8+fPn2c\/fCAAAQhAoL0ExsfHlf7RH\/1fPSdKj\/X6Vqm0Ty\/PsIuCNOpSuxG2vZ2W9w9+8ANp8aa9EIAABHpF4N69e+r+\/fsDfUbYNaSAz6Qzuxkx7nfr\/Rlh6+fBzVk1Z9g1BJxdQgACEIhMwD7DvnnzZiZvhB0Zst6d72NdpilFwjaX2i8uLgZmn+tL4npGuZ5Zru9r2x\/p9z1qCA27hAAEICCOgPSxvLWXxHUmGOGenZ1lcq1yxmxvn3+sSz\/LPTs7q3Z3d7P71fl68lkoPcjijioaDAEIQKAGAtLH8lYL25busKVJ9Vn4jRs3Cmd3jxK8kbbJiVFLnkoPcg15zy4hAAEIiCMgfSxvvbDbkBHSg9wGhrQBAhCAQNMEpI\/lCNshg6QH2aGLFIEABCDQeQLSx3KE7ZCi0oPs0EWKQAACEOg8AeljOcJ2SFHpQXboIkUgAAEIdJ6A9LEcYTukqPQgO3SRIhCAAAQ6T0D6WB5V2GZWtp7RPeplGtKyQnqQpfGmvRCAAATqICB9LI8qbAM4\/zYs6fKWHuQ6Ep99QgACEJBGQPpYXouw7SDm5T3qeee2Bl96kNvKlXZBAAIQSElA+lheu7BNMPS64FNTU1exkSRu6UFOeUBQFwQgAIG2EpA+ltcmbPt+tg7ey5cvr94\/bVYZkyJt6UFu68FDuyAAAQikJCB9LI8q7LykdSDMet35oBS92CNl4KrUJT3IVfpKWQhAAAJdJSB9LK9F2PmXbRQFH2F39ZCgXxCAAATaSQBhtzMuUVslPchRYbAzCEAAAkIJSB\/Lo55hC41habOlB7m0gxSAAAQg0AMC0sfyqMLW97AfPnyoHj9+rPb29l4Jv6TL4HbjpQe5B8chXYQABCBQSkD6WI6wS0OslPQgO3SRIhCAAAQ6T0D6WB4s7MnJSbWxsaEmJiacgn14eKiWl5edyralkPQgt4Uj7YAABCDQJAHpY3mwsG34ZZfEmwxUSN3SgxzSd7aFAAQg0BUC0sfyqMLuSlDz\/ZAe5K7GhX5BAAIQqEJA+liOsB2iLT3IDl2kCAQgAIHOE5A+lgcL26xu9ve\/\/119\/\/vfV0tLS0q\/XnPY5\/LyUq2srKijoyMxySE9yGJA01AIQAACNRKQPpYHC7tGtq3ZtfQgtwYkDYEABCDQIAHpYznCdkge6UF26CJFIAABCHSegPSxHGE7pKj0IDt0kSIQgAAEOk9A+lgeLOyiN3SNijr3sDt\/TNBBCEAAAq0k0HthtzIqkRslPciRcbA7CEAAAiIJSB\/Lg8+wRUatYqOlB7lidykOAQhAoJMEpI\/lCNshLaUH2aGLFIEABCDQeQLSx\/JgYfMcdudznA5CAAIQ6ASB3gu7E1Es6YT0IPchRvQRAhCAQBkB6WN58Bl2GaAu\/F16kLsQA\/oAAQhAIJSA9LG8FmEXPep1fn6eLVt6enoayjz59tKDnBwYFUIAAhBoIQHpY3l0YT948EDNzs6q\/Huv19fX1e3bt9XW1pba29trYSiHN0l6kEXBprEQgAAEaiIgfSyPKuzJyUm1sbGhLi4u1Pz8\/CvId3Z21BtvvCHuTFt6kGvKfXYLAQhAQBQB6WN5VGGbS+FPnz5Vy8vLrwRSn2VrYLytS1SO01gIQAACnSCAsK0wdv0M+9GjR+rZs2deifv8+XOlf\/hAAAIQgEAzBBB2jvvdu3fV4uKievLkycBZdhfuYYekmL7qsLa2hrRDILItBCAAgQACvRd2n17+8b3\/+4V68dd\/VE6Xz37mTfX1L05lX2S0uPlAAAIQgEB6Ar0Xdnrkr9ZoZqabv+zu7qrNzU2nppnL+B9++OHQbUyQlx7\/TP3y939y2q9d6L\/\/6021MfcFhF2ZHBtAAAIQiEcAYcdj6bUnLes7d+5cPS6W\/71sp3rm+tTUlBoleYRdRpG\/QwACEGg\/AYTdYIyGTXLTEtafokfLTHPzl\/IRdoOBpGoIQAACCQgg7Bzksnval5eX0R7rMnUdHBwMXM7WZ9kzMzND67FfWPLTn\/5Uzc3Nqf39fS6JJzhgqAICEIBAUwQQdo68vTjKe++9p95+++3sTFfPHl9YWFDb29vRVjobts8ql8XNrPYUwvZ9LIxHwpo6vKkXAhDoEgGEbUUzv3CKFueXvvSlq5XN9KNdRuAxkkCasH37zCNhvuTYDgIQgMC\/CSDsEcLWQtWXm1dXV9XR0VF2lm3\/HppIqYX9w4+O1a9+9\/Es8T\/87Z\/Oj3iZWeI+j4XxSFholrA9BCDQZwLj4+NK\/+iP\/q9eaVPqI7ZRlyY1k8BOTk6yRVP0GffDhw\/V48ePs8vg0oVtJ72W948++o3TcWCE7fNYGI+EOSGmEAQgAIFCAvfu3VP3798f+BvC\/gRHfr1wfU\/7xYsXmcD1327cuBHt5R++k87syFW5h22fIfucYSNsRhQIQAACaQnYZ9g3b97M5I2wrRjYE8\/eeuutbEnOsbExFXOGuK4u5LEu09wqwvYRrq4nxhm274Q1XT+T1tIOENQGAQi0kwD3sBuOi1nlzDxHXWWGuG66FGGHYGbSWgg9toUABLpCAGG3IJJlS5OOWkhFirB9Jqzp0DBprQUJShMgAIFWEEDYrQhDvY2ItTSpzyX1kMvp9uV4qfds6o0se4cABPpEAGEXRLtotbPz8\/Nok81SJxjCTk2c+iAAAQjEJ4Cwc0zN5enDw8POvQ\/b5wzZPsv12Z4z7PgHLXuEAAT6SQBhW3EfNmvbFLFnj5+enorJGM6wxYSKhkIAAhAYSgBhW2jyS5PmqeWf0ZaSVwhbSqRoJwQgAIHhBBA2Z9ilx0fIZe2Qbe3L8Uw6Kw0TBSAAgY4TQNi5AJvHpJ48ecI97E\/YhEg3ZFuE3fHRh+5BAAKVCPRe2GXvv87TjL3aWaVoeRbmkrgnODaDAAQg0CICvRd2i2JRW1MQdm1o2TEEIACBZAQQdjLUzVXUBWH7rkXOOuTN5R01QwACcQkg7AKe5j7266+\/fvXXly9fqq2trew1m9I+XRC2L3PWIfclx3YQgEDbCCDsXERGLZwyPT2tzEs62hbIUe3pgrB91iJnHXJJWUpbIQCBMgII2yLEwinF6RIy0ztkW92akO3NtjwSVjYM8HcIQEACAYRtRYmFU7opbO5\/SxiKaCMEIFBGAGFzhl2WI1HOcn3WIY91hl3awSEFuP\/tS47tIACBOggg7BxV7mG\/mmYxLks3KWzuf9cxdLBPCEAgNQGEXUCcWeKDUKQL2+fLAve\/Uw9F1AcBCJQRQNhlhDrw9y7MEg+Rbsi2TFjrwAFAFyDQEQIIu+Ae9ocffqg2Nzc7EmKlEPbP1C9\/\/6dK8eQMuxIuCkMAAgkIIGwLctks8QTxqKUKhI2wa0ksdgoBCCQlgLALzrBPTk4G3tSVNCI1VIawEXYNacUuIQCBxAQQdg64nnC2sLCgtre3RS5DWpQ\/CBthJx5XqA4CEKiBAMIuuCQ+NjY2FDWv1\/S7F+wz8UsHoakZ6tzDrmG0YZcQgEAQAYQdhE\/Gxpxhc4YtI1NpJQQgMIoAwu5BfiBshN2DNKeLEOg8AYTd+RDzWJfP5XguiffgwKCLEBBGAGF\/ErD19XWlX59pPhJfozks9zjD5gxb2LhEcyEAgQICCFsppWV9+\/ZttbW1lc0MN0uTPnnypBOPdyHsZoQ9Pj6u9I\/P5\/nz50r\/8IEABCBgCPRe2OYd2Plnr7XEb9y4oZaWltTp6anojEHY6YWtRb2yspKtMufz+cWvf6tWv\/1NpO0Dj20g0FECvRf2sNXN9Fu7ZmZmskH36OhIdPgRdnphG+a8KUz0oUPjIdAqAgj71i21tram9LuPl5eXr4KjhX3nzp2ry+StilrFxiDs5oTNhLeKyUpxCEBgKAGEjbBLD4+mFi\/RDWuq7tBZ4iFfkkLrLg0oBSAAAZEEEDbCLk3cpqSJsBezKz98IAABCGgCCBthlx4JCLu6NDnDLk0rCkAAAhUJIOxPhD1q\/XCbKWuJs5a4yzGGsF0oUQYCEKhCoPfCrgJLatkQeTR5WbrJus1VhUePHqlnz55VDr15rItJZ5XRsQEEIDCEAMLuQWogbP9Z4qHpgbBDCbI9BCBgCCDsHuQCwvYXts9z1DqlPvuZN9XXvzilEHYPDjC6CIFEBBB2ItBNVoOw\/YXtI9xYl\/IXF5kl3uRxQ90QaBsBhF1zRMxKamZS2\/HxsZqfnx9Zq1kudWJiIit3fn7+yhKpOzs7ampqamA\/ReV0AYSNsGtOc3YPAQgkIICwa4ScX\/Z02DKodhOMrC8uLjKx53\/XZYetfz6sKwgbYdeY5uwaAhBIRABh1whav0BEA7bXIy9bo7xoSVT99rCFhQW1vb2dvU3MiP\/g4EBtbm6W9gBhyxS27wx1nRC87av0sKAABMQRQNg1hkxfttYf+xJ4mWyL3hKWP6PWAp+bm1Orq6tOLyZB2DKFHZKaeoU0vUY+r+gMoci2EGgXAYRdUzyGXbYuuyxeJPn8ZXEt9enpaaf719zD\/kLQTO0mJ52FzlBn0lpNBze7hUBDBBB2TeDrFLaWut7\/1tZWdonc1KW7UvT+bhPkH350rH71u49XKvvD3\/6pXvz1H0697\/PSpE0KO7RuhO2U3hSCQKsJ6EWY9I\/+mAWZpB7br12\/fv1fbaRdp7CL+qsvk+sg7u\/vv3Jf2wjb3k7L+0cf\/cYJHcKuthyrhtoGZlIPaqekpBAEekLg3r176v79+wO9lXpsI+xPwjjqUrsRtn2JlTPs0Ud7iHARdk9GUroJgQQE7DPsmzdvZvJG2DWAr2vSWVFTXYQdeonVZ3up4pPabvvLgu8sc2aY1zAYsEsIRCDAPewIEIftoo7Hun7+85+rjY0NZZ7TNnXnH\/2y28QscZmzxH2+INnC9k1tZpj7kmM7CNRLAGHXyNec9Z6dnWWPdpXNENdNyU8g0\/+WF7R+Vnt2dlbt7u5m96vz9eS7hLD7KWyfWeZmDXSpl9xqPJzZNQQaJ4Cwaw5B2dKko567HrU0qZG2af6oJU8Rdj+F7XOGbm4FIOyaBwZ2DwEPAgjbA5q0TRA2wnbNWYTtSopyEEhPAGGnZ568RoSNsF2TDmG7kqIcBNITQNjpmSevEWEjbNekQ9iupCgHgfQEEHZ65slrRNgI2zXpELYrKcpBID0BhJ2eefIaETbCdk06hO1KinIQSE8AYadnnrxGhI2wXZMOYbuSohwE0hNA2OmZJ68RYSNs16RD2K6kKAeB9AQQdnrmyWtE2AjbNekQtispykEgPQGEnZ558hoRNsJ2TTqE7UqKchBITwBhp2eevEaEjbBdkw5hu5KiHATSE0DY6ZknrxFhI2zXpEPYrqQoB4H0BBB2eubJa0TYCNs16RC2KynKQSA9AYSdnnnyGhE2wnZNuqaFPT4+rvSPz4f3ePtQYxtJBBC2pGh5thVhI2zX1GlS2FrUKysrSuerz4f3ePtQYxtJBBC2pGh5thVhI2zX1GlS2CZPeY+3a7Qo1zcCCLsHEUfYCNs1zY2wHz16pJ49e+a62UA530vTIXnaZLu9ILERBDwIIGwPaNI2CRkIdV\/NYLj0uD\/iC+lzF5iF5LjvpemQPDXxaqLdIXWyLQSqEEDYVWgJLRsyEHZBPn36ohErXj6XpXXdn\/3Mm+rrX5xSPmfo5h52SLxC2724uKj0Fw4+EGgjAYTdxqhEbhPC7s+VgVjC9pGmXXdICvvUHeuKCMIOiRzb1k0AYddNuAX7R9gI2zUNY4nP50zXnJ0jbNdoUa5vBBB2DyKOsBG2a5rHEnZq6cZqN2fYrplCuSYIIOwmqCeuE2EjbNeUiyU+hO1KnHIQcCeAsN1ZiS2JsBG2a\/IibCadueYK5dITQNjpmSevEWEjbNekQ9h+wg5ZUlXHxvfZdde4Uq4bBBB2N+I4shcIG2G7pjnCri7s0CVVdWx8n113jSvlukEAYXcjjgi7gECIfEK21U0J2T5k277WHYuZz6SzkCVVdbzM7HifunswfNFFiwDC7kE6cIbNGbZrmscSn9RJZ6kXfLG\/YCFs1yztbzmE3YPYI2yE7ZrmfRe2K6eicj5fUtog7JD779x7D8mY6tsi7OrMxG2BsBG2a9L2XdipF3yxhe1zdu8a11Hl7t27F\/RK0\/fffz+bNFf1g+yrElNZnLa2tpTUqzGvXb9+\/V\/Vu92vLRA2wnbN+L4L2+csORYz1xjVUS7ki4pve37x69+q1W9\/00v2vnVK3w5hS4+gQ\/sRNsJ2SJOsSCz5pBaf1HbbzEOk6bOtrjvGcrA+dTPRzvWIHCyHsP24idoKYSNs14SVKj6p7Q79kiS136bdUi\/tuh5Pscsh7NhEW7g\/hI2wXdNSugB8zuz7Ks0m+23yLOS+fR\/vgSNs15FMcDmEjbBd0xdhkyspcsXkmWtdReX6uNgMwg7JGCHbImwGYddURdjkSopcMXnmc\/\/bvvfue0k95FE2XX9TZ\/cI2zU7BZdD2AzCrumLsMmVFLkSK898L6mHPMqm+TR1do+wXbNTcDmEzSDsmr6xBlKfe8khdYds2+S93L7WHSternldVC707N73y0LI2TnCDom4kG0RNsJ2TdVYAynCdiUe9ihd3+PlI92QR9nsL1juER4sqc\/OfRebMS+a8b0V4NvmWNv1duGUW7duqbW1NTU2NpaxPD4+VvPz84VcETbCdj3g+i6A1F80OMOufmy2hVnIlwXX43FYOYQdSjDh9kbW+pva8vKyyv+ebwrCrj4oSBVXWwaz1OIjXtVzvMlc6Xu8fGSv4yV9wZlenmGvr69na8qurKyoo6OjzM8PHjxQMzMzA\/9mxI2wqw9mfR9QfISLAKrnWZPMmqyb4yssVzjDTniGHFrVzs5Otgv7Erg5yz44OFCbm5sDVSDs6gcHA0p1ZghAFjPiJTdeCDuCgUeWAAAG\/klEQVTUoom2n5ycVBsbG+rk5CS7HG4+oy6LI+zqBybCrs4MAchiRrzkxgthJxJuaDUhwv7hR8fqV7\/7U+UmvP2f\/6G++b\/\/o3y2D9lWNzRk+6a2bbLdfa07JNZ9ZdZkv4lX2FiMsCtrrJkNfIRtHgXQZ9p8IAABCEBALoGmFm2JQax3k858hK1Bhy7FFyNY7AMCEIAABMIIhCy8ElZz+Na9E7ZGVnXSWThm9gABCEAAAhAII9BLYVd9rCsMMVtDAAIQgAAEwgn0UthmRvjZ2Vn2aFfZwinhmNkDBCAAAQhAIIxAL4WtkVVZmjQMMVtDAAIQgAAEwgn0Vtjh6NgDBCAAAQhAIB0BhJ2ONTVBAAIQgAAEvAkg7BJ05jGwiYmJrOT5+blaWlpSp6en3tDZ8OO122dnZ69Q7O7uvrIkbJ6Tnt0\/NTU18M\/EI242acYvXrwYWAUwbg393Nvdu3fV3NycWl1dvXp\/wTAS5Hn8HMmPN1LHDYQ9IjeMrC8uLrLJafnf46dVP\/aoD547d+6ora0ttbe3l8nb\/r2IwrDn5\/tBLE0v9dMT09PT6vDwEGFHRG7my+hd2i8cIs8jQh6xKyNrc1JgxhK9ibSTL4RdEui8SPQ35YWFBbW9vZ3Jhk81AsO+9BQ9G2\/vedTLWaq1gNJ5AvmrSAg7Xo7YZ3aXl5elwibP47E3eyoaW\/Q4rpcn3d\/fL72yF79F\/ntE2CPY6TOOGzduDHwL40zPP9n0lsMGpFGvN9XbVbmkGNbCfm1t8vnatWvZl1D9ZdS8J75fJOL31shafwHSn\/wrfYtqJM\/jx6Foj1K\/GCHsEflR9M2My+JhB9SwKxRll8XN5Vq7dqn3ocII1rc16xHUx7Zosaai2sjz+mJg77lsvEnTiuq1IGyEXT1rArbwFbb+8qS\/LJn73pLvQwXgq3VThF0fXldhk+f1xcDsWfLYgbARdv1HiFWDr7CHXT6UeB8qKfAKlSHsCrAqFnUVNnleEaxH8fyXIo9dNLYJwkbYSZMvprARTNzQwTMuT3tvIcImLvHiIlnWmgLCHpELTDqLd6CYPflOOitqCQNZ3PjAMy5PhF0fT589S5c1wi6JetHEBB7r8jlU\/r2Nz2Ndw7YhFmGxyG+NsOPyrCps8rw+\/l2QNcIuyY\/85ARdfGNjQ5mFVOpLr27vOb+QgcuMzfw2+TeudZtYmt4h7Po4u14SJ8\/jx0Czv3379tWE1fg1pNsjl8Qdpc3SpHGTsmxp0qJH6vLbHB8fZyvQ8YlDAGHH4Vi0l2HCJs\/rY673nH8rY742aYsEIex684W9QwACEIAABKIQQNhRMLITCEAAAhCAQL0EEHa9fNk7BCAAAQhAIAoBhB0FIzuBAAQgAAEI1EsAYdfLl71DAAIQgAAEohBA2FEwshMIQAACEIBAvQQQdr182TsEIAABCEAgCgGEHQUjO4EABCAAAQjUSwBh18uXvUMAAhCAAASiEEDYUTCyEwg0R0CvojU9PT2yAZeXl2pzc1PNzc2xtG5zoaJmCAQRQNhB+NgYAu0j4LpudftaTosgAIFRBBA2+QGBjhFA2B0LKN2BwCcEEDapAIGOERgm7PzrG\/XrSRcXF9UHH3yg3n33XTU2NpaR0C9V+c53vpO9mW7US2\/yL1Z4+fJlJ96I1LF0oDsdIoCwOxRMugIBTaCqsPU2W1tbam9vT9lvRNvd3c3uexe9ytTI\/vT09OqNaV16jSGZBIE2EkDYbYwKbYJAAIGqwn7y5IlaXl7Oahz2nnH9Gsg33nhDLS0tKS1p\/fs777yjVlZW1NHRUbZt\/v3xuhwfCEAgHgGEHY8le4JAKwhUFfb+\/n52Ju0q7Lfeekutra2ps7OzV95Hzv3zVqQAjegoAYTd0cDSrf4SSCVsc887T1o\/Qmafefc3EvQcAnEJIOy4PNkbBBonkErYT58+vbqU3ninaQAEekAAYfcgyHSxXwTqFra5h23f0zaE8\/e6+0We3kKgXgIIu16+7B0CyQmkEHbRLHEzw9zMLk\/ecSqEQMcJIOyOB5ju9Y9ACmFrqjyH3b\/cosfNEkDYzfKndghAAAIQgIATAYTthIlCEIAABCAAgWYJIOxm+VM7BCAAAQhAwIkAwnbCRCEIQAACEIBAswQQdrP8qR0CEIAABCDgRABhO2GiEAQgAAEIQKBZAgi7Wf7UDgEIQAACEHAigLCdMFEIAhCAAAQg0CwBhN0sf2qHAAQgAAEIOBFA2E6YKAQBCEAAAhBolgDCbpY\/tUMAAhCAAAScCCBsJ0wUggAEIAABCDRLAGE3y5\/aIQABCEAAAk4EELYTJgpBAAIQgAAEmiWAsJvlT+0QgAAEIAABJwII2wkThSAAAQhAAALNEkDYzfKndghAAAIQgIATgf8H\/JTFX\/PYrYMAAAAASUVORK5CYII=","height":237,"width":394}}
%---
