function plot_wsn_metrics(varargin)
%PLOT_WSN_METRICS Plot one or more metrics structs or struct arrays.
%   plot_wsn_metrics(metrics)
%   plot_wsn_metrics(prefix, metrics)

prefix = "";
argStart = 1;

if nargin >= 2 && (ischar(varargin{1}) || (isstring(varargin{1}) && isscalar(varargin{1})))
    prefix = string(varargin{1});
    argStart = 2;
end

assert(nargin >= argStart, 'Supply at least one valid metrics struct.');

% Flatten input just in case we only pass one
metricsList = {};
for i = argStart:nargin
    arg = varargin{i};
    for k = 1:numel(arg)
        metricsList{end + 1} = arg(k);
    end
end

fields = {'aliveNodes','residualEnergyJ','packetsAtBSCumulative', ...
    'avgResidualEnergyJ','energyConsumedPerRoundJ', ...
    'cumulativeEnergyConsumedJ'};
labels = {'Alive nodes','Total residual energy (J)', ...
    'Cumulative packets received at BS', ...
    'Average residual energy per alive node (J)', ...
    'Energy consumed per round (J)', ...
    'Cumulative energy consumption (J)'};

for j = 1:numel(fields)
    fig = figure('Name', labels{j});
    hold on
    grid on

    for i = 1:numel(metricsList)
        m = metricsList{i};
        y = m.(fields{j});
        if all(isnan(y))
            continue;
        end
        plot(m.rounds, y, 'LineWidth', 1.5, 'DisplayName', m.protocol);
    end

    xlabel('Simulation round')
    ylabel(labels{j})
    title(labels{j})

    if ~isempty(findobj(gca, 'Type', 'line'))
        legend('Location', 'best');
    end

    fileName = regexprep(labels{j}, '[^\w\-]+', '_');
    if strlength(prefix) > 0
        outFile = prefix + "_" + fileName + ".png";
    else
        outFile = fileName + ".png";
    end

    %try to export
    try
        exportgraphics(fig, outFile, 'Resolution', 300);
    catch
        saveas(fig, outFile);
    end
end
end