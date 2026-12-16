import WSN.*
import IDE.*

dir = slreq.export("sim_reqs.slreqx");

function [history, packets_received] = run_CRPIDE(net, ide, num_rounds, IDE_Interval)


packets_received = zeros([num_rounds, 1]);
history = cell(1, num_rounds);
ide.run(net, 200, 50, floor(net.VCH_Ratio * net.N)*2);
for r = 1:num_rounds
    net.Round = r;


    %run IDE every x rounds
    if IDE_Interval > 0 && mod(r-1, IDE_Interval) == 0

        ide.run(net, 50, 50, 20);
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
    net.execute_member_assignment()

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
function [history, packets_received] = run_simulation(base_net, CRPIDE_PARAM_STRUCT, num_rounds, IDE_Interval)
    [net, ide] = initialize_protocol(base_net, CRPIDE_PARAM_STRUCT);
    [history, packets_received] = run_CRPIDE(net, ide, num_rounds, IDE_Interval);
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


net = WSN();

network_dim = 100;
num_trials = 5;


%% WSN Network Setup
net.N = 100;                 % Total nodes
net.field_width = network_dim;             % Field width (meters)
net.field_height = network_dim;            % Field height (meters)
net.E_init = 0.5;          % Initial energy (Joules)
net.k_data = 1500;        % Data packet size (bits)
net.E_DA = 5e-9;             % Data Aggregation Energy (5 nJ/bit/signal)
net.P = .05;                 % Desired portion of CHs
net.Round = 1;               % Current Round
net.Sensor_Range = hypot(network_dim, network_dim); % Sensor range, default to max
net.VCH_Ratio = .1;
num_rounds = 2000;

% Topo func (currently a random rectangle with BS at center

net.generate_wsn_topology();


simulations = {
    struct('name', 'CRPIDE', 'wsn_net', net, 'IDE_Params', struct('alpha', 3, 'beta', 3 , 'gamma', 4, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', .2), 'ide_Interval', -1);
    % struct('name', 'CRPIDE MH 1_2', 'wsn_net', net, 'IDE_Params', struct('alpha', 3, 'beta', 3, 'gamma', 5, 'delta', .5, 'epsilon', 0, 'grid_range_scaler', .2), 'ide_Interval', -1);
    % struct('name', 'CRPIDE MH 1', 'wsn_net', net, 'IDE_Params', struct('alpha', 3, 'beta', 3, 'gamma', 5, 'delta', 1, 'epsilon', 0, 'grid_range_scaler', .2), 'ide_Interval', -1);
    % struct('name', 'CRPIDE MH 2', 'wsn_net', net, 'IDE_Params', struct('alpha', 3, 'beta', 3, 'gamma', 5, 'delta', 2, 'epsilon', 0, 'grid_range_scaler', .2), 'ide_Interval', -1);
    % struct('name', 'CRPIDE MH 2_5', 'wsn_net', net, 'IDE_Params', struct('alpha', 3, 'beta', 3, 'gamma', 5, 'delta', 2.5, 'epsilon', 0, 'grid_range_scaler', .2), 'ide_Interval', -1);
    % struct('name', 'CRPIDE MH 3', 'wsn_net', net, 'IDE_Params', struct('alpha', 3, 'beta', 3, 'gamma', 5, 'delta', 3, 'epsilon', 0, 'grid_range_scaler', .2), 'ide_Interval', -1);
    % struct('name', 'CRPIDE MH 4', 'wsn_net', net, 'IDE_Params', struct('alpha', 3, 'beta', 3, 'gamma', 5, 'delta', 4, 'epsilon', 0, 'grid_range_scaler', .2), 'ide_Interval', -1);

    % struct('name', 'CRPIDE GF 0_2', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', 0.2), 'ide_Interval', -1);
    % struct('name', 'CRPIDE GF 0_3', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', 0.3), 'ide_Interval', -1);
    % struct('name', 'CRPIDE GF 0_4', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', 0.4), 'ide_Interval', -1);
    % struct('name', 'CRPIDE GF 0_5', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', 0.5), 'ide_Interval', -1);
    % struct('name', 'CRPIDE GF 0_6', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', 0.6), 'ide_Interval', -1);
    % struct('name', 'CRPIDE GF 0_7', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', 0.7), 'ide_Interval', -1);

    % struct('name', 'CRPIDE DYN 1_2', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', .5, 'delta', 0), 'ide_Interval',  100);
    % struct('name', 'CRPIDE DYN 1', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 1, 'delta', 0), 'ide_Interval', 100);
    % struct('name', 'CRPIDE DYN 2_5', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 2.5, 'delta', 0), 'ide_Interval', 100);
    % struct('name', 'CRPIDE DYN 3', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 3, 'delta', 0), 'ide_Interval', 100);
    % struct('name', 'CRPIDE DYN 4', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 4, 'delta', 0), 'ide_Interval', 100);
    % 
    % struct('name', 'CRPIDE Combo 1-1', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 1, 'delta', 1), 'ide_Interval', 100);
    % struct('name', 'CRPIDE Combo 2-2', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 2, 'delta', 2), 'ide_Interval', 100);
    % struct('name', 'CRPIDE Combo 2-3', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 3, 'delta', 2), 'ide_Interval', 100);
};

allMetrics = cell(num_trials, 1);
allPackets = cell(num_trials, 1);

for trial = 1:num_trials
    results = repmat(struct('name', "", 'history', [], 'packets', []), numel(simulations), 1);
    for i = 1:numel(simulations)
        [results(i).history, results(i).packets] = run_simulation( ...
            net, simulations{i}.IDE_Params, num_rounds, simulations{i}.ide_Interval);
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

export_wsn_metrics(result_metrics, ['CRPIDE_100.csv']);
plot_wsn_metrics("CRPIDE_100", result_metrics);



%Visualize trial 1 only. History is a cell of network object copies
for i = 1:numel(simulations)
    simulations{i}.wsn_net.visualize_WSN_history(historyVizResults(i).history, simulations{i}.name)
end
