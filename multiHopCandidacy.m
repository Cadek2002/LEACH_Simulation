
function penalty = multiHopCandidacy(VCH_positions, context)

    cutoffAngle = pi/4;
    BS = context.BS;
    range = context.Sensor_Range;

    numVCH = size(VCH_positions, 1);

    if numVCH < 2
        penalty = 1;
        return;
    end

    % Base station coordinates
    bsPosition = [BS.x, BS.y];

    % Calculate the distance from each VCH to the base station
    bsDistances = zeros(numVCH, 1);

    for i = 1:numVCH
        dx = VCH_positions(i, 1) - bsPosition(1);
        dy = VCH_positions(i, 2) - bsPosition(2);

        bsDistances(i) = sqrt(dx^2 + dy^2);
    end

    % Identify VCHs that could act as relay nodes
    relayCandidates = cell(numVCH, 1);

    for i = 1:numVCH
        for j = 1:numVCH

            % A relay different VCH closer to the BS
            if i ~= j && bsDistances(j) < bsDistances(i)
                relayCandidates{i} = [relayCandidates{i}; j];
            end

        end
    end

    % Calculate the angle between each VCH and potential relay
    angleScores = cell(numVCH, 1);
    % Store the distance suitability penalties for each relay
    distanceScores = cell(numVCH, 1);

    for i = 1:numVCH
        candidates = relayCandidates{i};
        angleScores{i} = zeros(length(candidates), 1);
        distanceScores{i} = zeros(length(candidates), 1);

        for k = 1:length(candidates)
            j = candidates(k);

            % Vector from current VCH to relay
            v1 = bsPosition - VCH_positions(i, :);

            % Vector from relay to base station
            v2 = bsPosition - VCH_positions(j, :);

            % Calculate angle between two vectors
            denominator = norm(v1) * norm(v2);

            if denominator > 0
                cosTheta = dot(v1, v2) / denominator;
                cosTheta = max(-1, min(1, cosTheta));
                angleScores{i}(k) = acos(cosTheta);
            end

            % Compare two hop distances
            distanceToRelay = norm(v1);
            distanceRelayToBS = norm(v2);

            if distanceToRelay > 0 && distanceRelayToBS > 0
                ratio = distanceToRelay / distanceRelayToBS;

                % A ratio close to 1 means two hops are balanced
                distanceScores{i}(k) = 1 - exp(-abs(log(ratio)));
            else
                distanceScores{i}(k) = 1;
            end
        end
    end
    % Calculate the multihop candidacy penalty
    totalPenalty = 0;

    for i = 1:numVCH
        candidates = relayCandidates{i};

        % Only exempt the uniquely closest VCH to the BS.
        [minDistance, ~] = min(bsDistances);
        closestVCHs = find(abs(bsDistances - minDistance) < 1e-9);

        if isscalar(closestVCHs) && i == closestVCHs(1)
            continue;
        end

        % Penalize VCHs that have no closer relay.
        if isempty(candidates)
            totalPenalty = totalPenalty + 1;
            continue;
        end
        
        % Smooth angle penalty (tapers to 1 at the cutoff)
        t = min(angleScores{i} / cutoffAngle, 1);
        anglePenalty = 0.5 * (1 - cos(pi * t));
        
        % Combine with distance penalty; no hard validity filter needed
        combinedScores = 0.5 * anglePenalty + 0.5 * distanceScores{i};
        
        totalPenalty = totalPenalty + min(combinedScores);
    end

    % Normalize penalty between 0 and 1
    penalty = totalPenalty / numVCH;

end
