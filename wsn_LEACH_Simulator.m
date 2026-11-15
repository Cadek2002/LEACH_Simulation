import WSN.*
import IDE.*

function [history, packets_received] = run_CRPIDE(net, ide, num_rounds, IDE_Interval)


packets_received = zeros([num_rounds, 1]);
history = cell(1, num_rounds);
ide.run(net, 200, 50, net.VCH_Ratio * 2 * net.N)
for r = 1:num_rounds
    net.Round = r;


    %run IDE every x rounds
    if IDE_Interval > 0 && mod(r-1, IDE_Interval) == 0

        ide.run(net, 50, 50, 20)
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

function [history, packets_received] = run_simulation(base_net, CRPIDE_PARAM_STRUCT, num_rounds, IDE_Interval)
    [net, ide] = initialize_protocol(base_net, CRPIDE_PARAM_STRUCT);
    [history, packets_received] = run_CRPIDE(net, ide, num_rounds, IDE_Interval);
end

%womp womp
clear; clc; close all;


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
num_rounds = 1500;

% Topo func (currently a random rectangle with BS at center

net.generate_wsn_topology();



simulations = {
    struct('name', 'CRPIDE', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 0, 'epsilon', 0, 'grid_range_scaler', .5), 'ide_Interval', -1);
    %struct('name', 'CRPIDE MH 1_2', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', .5, 'epsilon', 0), 'ide_Interval', -1);
    %struct('name', 'CRPIDE MH 1', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 1, 'epsilon', 0), 'ide_Interval', -1);
    struct('name', 'CRPIDE MH 2', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 2, 'epsilon', 0), 'ide_Interval', -1);
    %struct('name', 'CRPIDE MH 2_5', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 2.5, 'epsilon', 0), 'ide_Interval', -1);
    %struct('name', 'CRPIDE MH 3', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 3, 'epsilon', 0), 'ide_Interval', -1);
    struct('name', 'CRPIDE MH 4', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'delta', 4, 'epsilon', 0), 'ide_Interval', -1);

    % struct('name', 'CRPIDE DYN 1_2', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', .5, 'delta', 0), 'ide_Interval',  100);
    % struct('name', 'CRPIDE DYN 1', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 1, 'delta', 0), 'ide_Interval', 100);
    % struct('name', 'CRPIDE DYN 2_5', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 2.5, 'delta', 0), 'ide_Interval', 100);
    % struct('name', 'CRPIDE DYN 3', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 3, 'delta', 0), 'ide_Interval', 100);
    % struct('name', 'CRPIDE DYN 4', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 4, 'delta', 0), 'ide_Interval', 100);
    % 
    struct('name', 'CRPIDE Combo 3-4', 'wsn_net', net, 'IDE_Params', struct('alpha', 2, 'beta', 2, 'gamma', 3, 'epsilon', 4, 'delta', 3), 'ide_Interval', 100);

};




results = repmat(struct('name', "", 'history', [], 'packets', []), numel(simulations), 1);

for i = 1:numel(simulations)
    [results(i).history, results(i).packets] = run_simulation(net, simulations{i}.IDE_Params, num_rounds, simulations{i}.ide_Interval);
    results(i).name = simulations{i}.name;
end

%net.Copy()
%net.visualize_WSN_history(CRPIDE_Enhanced_history)

% Metrics after the complete LEACH simulation

simulations{1}.wsn_net.visualize_WSN_history(results(1).history)
simulations{4}.wsn_net.visualize_WSN_history(results(2).history)

result_metrics = collect_wsn_metrics({results.history}, {results.packets}, {results.name});
export_wsn_metrics(result_metrics, 'Multihop_Factor_Weight_Testing.csv');
plot_wsn_metrics(result_metrics);
% fprintf('FND: %g, HND: %g, LND: %g (NaN = not reached)\n', ...
%     leachMetrics.FND, leachMetrics.HND, leachMetrics.LND);
