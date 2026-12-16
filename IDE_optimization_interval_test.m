import WSN.*
import IDE.*


function [history, packets_received] = run_CRPIDE(net, ide, num_rounds, IDE_Interval, initial_iterations, initial_population, periodic_iterations, periodic_population)

if nargin < 5
    initial_iterations = 200;
end

if nargin < 6
    initial_population = 50;
end

if nargin < 7
    periodic_iterations = 50;
end

if nargin < 8
    periodic_population = 50;
end

packets_received = zeros([num_rounds, 1]);
history = cell(1, num_rounds);
ide.run(net, initial_iterations, initial_population, floor(net.VCH_Ratio * net.N)*2);
for r = 1:num_rounds
    net.Round = r;


    %run IDE every x rounds
    if IDE_Interval > 0 && mod(r-1, IDE_Interval) == 0

        ide.run(net, periodic_iterations, periodic_population, 20);
        % disp(ide.top_member)
        % 
        % progress = (net.Round - 1) / max(num_rounds - 1, 1);
        % 
        % VCH_positions = reshape(ide.top_member_vector, 2, []).';
        % 
        % f4 = multiHopCandidacy(VCH_positions, net.BS);
        % 
        % f5 = residualEnergyFactor( ...
        %     VCH_positions, net.nodes, net.E_init, ide.mu);
        % 
        % dynamicEnergy = progress * f5;
        % 
        % fprintf('Round %d: f4 = %.4f, f5 = %.4f, Dynamic Energy = %.4f\n', ...
        %     r, f4, f5, dynamicEnergy);

    end


    % Clustering Algo
    %net.CRPIDE_Clustering(ide);



    net.CRPIDE_Clustering(ide);
    net.CRPIDE_ClusterAssignment(ide);

    % if any([net.nodes(net.ch_indices).E] <= 0)
    %     error('A dead node was selected as a cluster head!');
    % else
    %     %disp('CH check passed: all selected cluster heads are alive.');
    % end

    %Member Nodes send data to cluster heads
    net.execute_member_assignment();

    %Build CH transmission plan and execute
    transmission_plan = net.CRPIDE_Transmission_Plan(ide);
    packets_received(r) = net.execute_transmission_plan(transmission_plan);
    %save net state to history
    history{r} = copy(net);
end

end

function [net, ide] = initialize_protocol(base_net, CRPIDE_PARAM_STRUCT)
    net = base_net.copy();
    ide = IDE(CRPIDE_PARAM_STRUCT);

end

%Helper
function [history, packets_received] = run_simulation(base_net, CRPIDE_PARAM_STRUCT, num_rounds, IDE_Interval, initial_iterations, initial_population, periodic_iterations, periodic_population)

    if nargin < 5
        initial_iterations = 200;
    end
    if nargin < 6
        initial_population = 50;
    end
    if nargin < 7
        periodic_iterations = 50;
    end
    if nargin < 8
        periodic_population = 50;
    end

    [net, ide] = initialize_protocol(base_net, CRPIDE_PARAM_STRUCT);
    [history, packets_received] = run_CRPIDE(net, ide, num_rounds, IDE_Interval, initial_iterations, initial_population, periodic_iterations, periodic_population);
end

%For multi-trial runs, just aggregate literally everythiung by average
function avgMetrics = average_wsn_metrics(metricsRuns)
assert(~isempty(metricsRuns), 'metricsRuns cannot be empty.');

avgMetrics   = metricsRuns{1};            % same struct array shape as one trial
numTrials    = numel(metricsRuns);
numProtocols = numel(avgMetrics);

for p = 1:numProtocols
    % Trials can end at different lengths, so truncate to the shortest
    nRounds   = min(cellfun(@(m) numel(m(p).rounds), metricsRuns));
    refRounds = numel(metricsRuns{1}(p).rounds);
    fields    = fieldnames(avgMetrics(p));

    for f = 1:numel(fields)
        field = fields{f};
        ref   = metricsRuns{1}(p).(field);

        if strcmp(field, 'rounds')
            r = ref(1:nRounds);
            avgMetrics(p).rounds = r(:);

        elseif (isnumeric(ref) || islogical(ref)) && numel(ref) == refRounds && refRounds > 1
            % Per-round series
            samples = nan(numTrials, nRounds);
            for t = 1:numTrials
                y = double(metricsRuns{t}(p).(field));
                y = y(:);
                samples(t, :) = y(1:nRounds).';
            end
            avgMetrics(p).(field) = mean(samples, 1, 'omitnan').';

        elseif (isnumeric(ref) || islogical(ref)) && isscalar(ref)
            % Scalars (e.g. FND/HND/LND); NaN = not reached, so skip those
            vals = cellfun(@(m) double(m(p).(field)), metricsRuns);
            avgMetrics(p).(field) = mean(vals, 'omitnan');
        end
        % anything else (name, etc.) keeps the trial-1 value
    end
end
end

function avgPackets = average_packets(allPackets)
% allPackets{trial}{sim} = [num_rounds x 1] vector
numSims = numel(allPackets{1});
avgPackets = cell(numSims, 1);
for s = 1:numSims
    nRounds = min(cellfun(@(c) numel(c{s}), allPackets));
    samples = nan(numel(allPackets), nRounds);
    for t = 1:numel(allPackets)
        y = allPackets{t}{s}(:);
        samples(t, :) = y(1:nRounds).';
    end
    avgPackets{s} = mean(samples, 1, 'omitnan').';
end
end

%womp womp.
clear; clc; close all;

rng(42);  % Set fixed random seed for reproducibility


net = WSN();

%% WSN Network Setup
net.N = 200;                 % Total nodes
net.field_width = 400;             % Field width (meters)
net.field_height = 400;            % Field height (meters)
net.E_init = 0.5;          % Initial energy (Joules)
net.k_data = 1500;        % Data packet size (bits)
net.E_DA = 5e-9;             % Data Aggregation Energy (5 nJ/bit/signal)
net.P = .05;                 % Desired portion of CHs
net.Round = 1;               % Current Round
net.Sensor_Range = 80; % Sensor range, default to max
net.VCH_Ratio = .1;
%Scaled down for reproducibility 
num_rounds = 50;







simulations = {

    % IDE OPTIMIZATION INTERVAL

    struct('name', 'Interval -1 (Baseline)', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', .5), 'ide_Interval', -1, 'initial_iterations', 200, 'initial_population', 50, 'periodic_iterations', 50, 'periodic_population', 50);

    struct('name', 'Interval 25', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', .5), 'ide_Interval', 25, 'initial_iterations', 200, 'initial_population', 50, 'periodic_iterations', 50, 'periodic_population', 50);

    struct('name', 'Interval 50', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', .5), 'ide_Interval', 50, 'initial_iterations', 200, 'initial_population', 50, 'periodic_iterations', 50, 'periodic_population', 50);

    struct('name', 'Interval 100', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', .5), 'ide_Interval', 100, 'initial_iterations', 200, 'initial_population', 50, 'periodic_iterations', 50, 'periodic_population', 50);
};




%Scaled down for reproducibility 
num_trials = 1;
allMetrics = cell(num_trials, 1);
allPackets = cell(num_trials, 1);

for trial = 1:num_trials

    % Generate a new network topology for each trial
    net.generate_wsn_topology();

    results = repmat(struct('name', "", 'history', [], 'packets', []), numel(simulations), 1);
    for i = 1:numel(simulations)
        [results(i).history, results(i).packets] = run_simulation( ...
            net, simulations{i}.IDE_Params, num_rounds, simulations{i}.ide_Interval, ...
            simulations{i}.initial_iterations, simulations{i}.initial_population, ...
            simulations{i}.periodic_iterations, simulations{i}.periodic_population);
        results(i).name = simulations{i}.name;
    end
    if trial == 1
        historyVizResults = results;   % keep one trial for visualization
    end
    allMetrics{trial} = collect_wsn_metrics({results.history}, {results.packets}, {results.name});
    allPackets{trial} = {results.packets};
end

result_metrics = average_wsn_metrics(allMetrics);   % one entry per simulation
avg_packets    = average_packets(allPackets);       % one vector per simulation

% IDE OPTIMIZATION INTERVAL TEST
export_wsn_metrics(result_metrics, 'IDE_Optimization_Interval_Testing.csv');
plot_wsn_metrics("IDE Optimization Interval Testing", result_metrics);


% Visualize trial 1 only. History is a cell of network object copies, so it can't be averaged.
for i = 1:numel(simulations)
    simulations{i}.wsn_net.visualize_WSN_history(historyVizResults(i).history);
end