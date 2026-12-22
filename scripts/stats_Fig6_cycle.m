% Repeated-measures ANOVA and Bonferroni pairwise tests for Figure 6 C-F.
% Reads results/AnalysisDevNB.mat and writes results/statistics/AnalysisDevNB/.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
inFile = fullfile(projectRoot, 'results', 'AnalysisDevNB.mat');
S = load(inFile);

outDir = fullfile(projectRoot, 'results', 'statistics', 'AnalysisDevNB');
if ~isfolder(outDir)
    mkdir(outDir);
end

DIV = S.DIV;
metrics = { ...
    'Wave-amp',          S.Wave_amp36well3Tp,     'uV/ms'; ...
    'T-half',            S.T_half36well3Tp,       'ms'; ...
    'NB duration',       S.NB_dur36well3Tp,       'ms'; ...
    'NB-Intv duration',  S.Intv_dur36well3Tp,     'ms'; ...
    'T',                 S.T_period36well3Tp,     'ms'; ...
    'NB fraction',       S.NB_fraction36well3Tp,  '%'};

pairIdx = [1 2; 2 3; 1 3];
pairName = ["DIV29-32"; "DIV32-35"; "DIV29-35"];
pairOnFigure = [true; true; false];

metadata = struct();
metadata.created = datestr(now, 31);
metadata.matlab = version;
metadata.input = inFile;
metadata.design = 'One-way repeated-measures ANOVA; WellID is the subject';
metadata.timeLevels = DIV;
metadata.pairwiseCorrection = 'Bonferroni within each metric, 3 unique pairs';
metadata.differenceDirection = 'later DIV minus earlier DIV';
metadata.figurePairs = pairName(pairOnFigure);

nM = size(metrics, 1);
descriptive = struct([]);
anova = struct([]);
pairwise = struct([]);

sumRows = {};
anovaRows = {};
pairRows = {};

for m = 1:nM
    name = metrics{m, 1};
    Xtp = metrics{m, 2};          % 3 x 36, rows = time
    unit = metrics{m, 3};
    X = Xtp.';                    % 36 x 3, rows = wells
    ok = all(isfinite(X), 2);
    nWell = nnz(ok);
    Xok = X(ok, :);

    descriptive(m).metric = name;
    descriptive(m).unit = unit;
    descriptive(m).n = nWell;
    descriptive(m).excludedWells = S.WellID(~ok);
    descriptive(m).mean = mean(Xok, 1);
    descriptive(m).sd = std(Xok, 0, 1);
    descriptive(m).sem = descriptive(m).sd ./ sqrt(nWell);

    for t = 1:3
        sumRows(end+1, :) = {name, unit, DIV(t), nWell, ...
            descriptive(m).mean(t), descriptive(m).sd(t), descriptive(m).sem(t)}; %#ok<AGROW>
    end

    tbl = array2table(Xok, 'VariableNames', {'DIV29','DIV32','DIV35'});
    within = table(DIV(:), 'VariableNames', {'Time'});
    rm = fitrm(tbl, 'DIV29-DIV35 ~ 1', 'WithinDesign', within);
    ran = ranova(rm);

    anova(m).metric = name;
    anova(m).n = nWell;
    anova(m).table = ran;
    anova(m).F = local_ranova_value_(ran, 'F');
    anova(m).DF1 = local_ranova_value_(ran, 'DF', 1);
    anova(m).DF2 = local_ranova_value_(ran, 'DF', 2);
    anova(m).p = local_ranova_value_(ran, 'pValue');
    anova(m).pGG = local_ranova_optional_(ran, {'pValueGG','pValueGGCorr'});
    anova(m).epsilonGG = local_ranova_optional_(ran, {'Epsilon','epsGG','GG'});
    try
        mt = mauchly(rm);
        anova(m).mauchly = mt;
        if istable(mt) && any(strcmpi(mt.Properties.VariableNames, 'W'))
            anova(m).mauchlyW = mt.W(1);
        end
        if istable(mt) && any(strcmpi(mt.Properties.VariableNames, 'pValue'))
            anova(m).mauchlyP = mt.pValue(1);
        end
    catch
        anova(m).mauchly = [];
    end

    mcRaw = multcompare(rm, 'Time', 'ComparisonType', 'lsd');
    mcBonf = multcompare(rm, 'Time', 'ComparisonType', 'bonferroni');

    pairwise(m).metric = name;
    pairwise(m).n = nWell;
    pairwise(m).pair = pairName;
    pairwise(m).onFigure = pairOnFigure;
    pairwise(m).diff = nan(3, 1);
    pairwise(m).semDiff = nan(3, 1);
    pairwise(m).ciLow = nan(3, 1);
    pairwise(m).ciHigh = nan(3, 1);
    pairwise(m).pRaw = nan(3, 1);
    pairwise(m).pBonf = nan(3, 1);

    for p = 1:3
        iEarly = pairIdx(p, 1);
        iLate = pairIdx(p, 2);
        d = Xok(:, iLate) - Xok(:, iEarly);
        pairwise(m).diff(p) = mean(d);
        pairwise(m).semDiff(p) = std(d, 0) / sqrt(nWell);

        [pRaw, ciRaw] = local_pair_stats_(mcRaw, DIV(iEarly), DIV(iLate));
        [pBonf, ~] = local_pair_stats_(mcBonf, DIV(iEarly), DIV(iLate));
        pairwise(m).pRaw(p) = pRaw;
        pairwise(m).pBonf(p) = pBonf;
        % local_pair_stats_ already returns CI for later DIV minus earlier DIV.
        if all(isfinite(ciRaw))
            pairwise(m).ciLow(p) = ciRaw(1);
            pairwise(m).ciHigh(p) = ciRaw(2);
        end

        pairRows(end+1, :) = {name, unit, pairName(p), nWell, ...
            pairwise(m).diff(p), pairwise(m).semDiff(p), ...
            pairwise(m).ciLow(p), pairwise(m).ciHigh(p), ...
            pRaw, pBonf, pairOnFigure(p), 'Bonferroni within metric'}; %#ok<AGROW>
    end

    anovaRows(end+1, :) = {name, unit, nWell, anova(m).F, anova(m).DF1, ...
        anova(m).DF2, anova(m).p, anova(m).pGG, anova(m).epsilonGG}; %#ok<AGROW>
end

stats = struct();
stats.metadata = metadata;
stats.descriptive = descriptive;
stats.anova = anova;
stats.pairwise = pairwise;
save(fullfile(outDir, 'AnalysisDevNB_stats.mat'), 'stats');

summaryTbl = cell2table(sumRows, 'VariableNames', ...
    {'metric','unit','DIV','n','mean','SD','SEM'});
anovaTbl = cell2table(anovaRows, 'VariableNames', ...
    {'metric','unit','n','F','DF1','DF2','p','pGG','epsilonGG'});
pairTbl = cell2table(pairRows, 'VariableNames', ...
    {'metric','unit','pair','n','diff_late_minus_early','semDiff', ...
    'ciLow','ciHigh','pRaw','pBonferroni','shownOnFigure','correction'});
writetable(summaryTbl, fullfile(outDir, 'AnalysisDevNB_summary.csv'));
writetable(anovaTbl, fullfile(outDir, 'AnalysisDevNB_anova.csv'));
writetable(pairTbl, fullfile(outDir, 'AnalysisDevNB_pairwise.csv'));

fprintf('Wrote Figure 6 statistics to %s\n', outDir);

function v = local_ranova_value_(ran, field, row)
    if nargin < 3
        row = 1;
    end
    names = ran.Properties.VariableNames;
    if ~any(strcmp(names, field))
        v = NaN;
        return
    end
    col = ran.(field);
    if numel(col) < row
        v = NaN;
    else
        v = col(row);
    end
end

function v = local_ranova_optional_(ran, candidates)
    v = NaN;
    names = ran.Properties.VariableNames;
    for i = 1:numel(candidates)
        hit = find(strcmpi(names, candidates{i}), 1);
        if ~isempty(hit)
            col = ran.(names{hit});
            v = col(1);
            return
        end
    end
end

function [p, ci] = local_pair_stats_(mc, t1, t2)
    p = NaN;
    ci = [NaN NaN];
    vnames = mc.Properties.VariableNames;
    c1 = local_find_name_(vnames, {'Time_1','Time1'});
    c2 = local_find_name_(vnames, {'Time_2','Time2'});
    pName = local_find_name_(vnames, {'pValue','p_value'});
    loName = local_find_name_(vnames, {'Lower','ciLower'});
    hiName = local_find_name_(vnames, {'Upper','ciUpper'});
    a = local_to_num_(mc.(c1));
    b = local_to_num_(mc.(c2));
    idx = find((a == t1 & b == t2) | (a == t2 & b == t1), 1, 'first');
    if isempty(idx)
        return
    end
    p = mc.(pName)(idx);
    if ~isempty(loName) && ~isempty(hiName)
        lo = mc.(loName)(idx);
        hi = mc.(hiName)(idx);
        % multcompare difference is level1 - level2 as stored in the row.
        if a(idx) == t1 && b(idx) == t2
            % stored as early - late; caller wants late - early
            ci = [-hi, -lo];
        else
            ci = [lo, hi];
        end
    end
end

function name = local_find_name_(vnames, candidates)
    name = '';
    for i = 1:numel(candidates)
        hit = find(strcmpi(vnames, candidates{i}), 1);
        if ~isempty(hit)
            name = vnames{hit};
            return
        end
    end
end

function x = local_to_num_(x)
    if iscategorical(x)
        x = double(string(x));
    elseif isstring(x) || iscellstr(x)
        x = str2double(string(x));
    end
end
