
function penalty = multiHopCandidacy(VCH_positions, context)
    BS = [context.BS.x, context.BS.y];
    commRange = context.Sensor_Range;   % confirm this is the VCH-VCH link range
    N = size(VCH_positions, 1);

    if N < 2
        penalty = 1;   % revisit: a lone VCH has no relay option
        return;
    end

    dBS = vecnorm(VCH_positions - BS, 2, 2);
    exempt = abs(dBS - min(dBS)) < 1e-9;   % all tied-closest VCHs
    idx = find(~exempt)';

    if isempty(idx)
        penalty = 0;
        return;
    end

    total = 0;
    for i = idx
        D = dBS(i);
        cand = find(dBS < D);                              % strictly closer to BS

        a  = VCH_positions(cand,:) - VCH_positions(i,:);   % i -> relay
        b  = BS - VCH_positions(cand,:);                   % relay -> BS
        d1 = vecnorm(a, 2, 2);
        d2 = vecnorm(b, 2, 2);

        cosT  = sum(a .* b, 2) ./ max(d1 .* d2, eps);      % cos of detour angle at relay
        score = 1 - 4 * d1 .* d2 .* cosT / D^2;            % 1 - 2*(d1*d2*cos)/(D^2/2)
        score = min(max(score, 0), 1);
        score(d1 > commRange) = 1;                         % out-of-range hop

        total = total + min(score);
    end

    penalty = total / numel(idx);
end
