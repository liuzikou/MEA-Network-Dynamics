% Figure 6: developmental burst features, cycle metrics, and heatmaps.
% Reads saved analysis and statistics. Does not recompute raw recordings.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(projectRoot, 'src', 'visualization'));

S = load(fullfile(projectRoot, 'results', 'AnalysisDevNB.mat'));
statsFile = fullfile(projectRoot, 'results', 'statistics', 'AnalysisDevNB', ...
    'AnalysisDevNB_stats.mat');
stats = load(statsFile);
stats = stats.stats;

fig = figure('Visible', 'off');
fig.Units = 'inches';
fig.Position = [1, 1, 7120/600, 7732/600 * 4/3];

tl = tiledlayout(fig, 4, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
xDiv = [29 32 35];
green = [0.000 0.373 0.318];
blue = [0 0 1];
red = [1 0 0];
divLabels = ["DIV29" "DIV32" "DIV35"];

axA = nexttile(tl);
[~, hA] = plot_3pairs_bar(S.MSA_NB36well3Tp, S.MSA_Intv36well3Tp);
style_pairs_bar_(axA, hA, divLabels);
title(axA, "MSA in NB vs NB-Intv");
ylabel(axA, "Mean spike amplitude (\muV)");
ylim(axA, [10 18]);

axB = nexttile(tl);
[~, hB] = plot_3pairs_bar(S.MSR_NB36well3Tp, S.MSR_Intv36well3Tp);
style_pairs_bar_(axB, hB, divLabels);
title(axB, "MSR in NB vs NB-Intv");
ylabel(axB, "Mean spike rate (Hz)");

axC = nexttile(tl);
plot_dev_line_(axC, xDiv, S.Wave_amp36well3Tp, green, 'o', '-');
ylim(axC, [0 2.05]);
add_pair_stars_(axC, xDiv, stats.pairwise(1), 1, green);
title(axC, "Wave-amp during maturation");
ylabel(axC, "Wave-amp (\muV/ms)");

axD = nexttile(tl);
plot_dev_line_(axD, xDiv, S.T_half36well3Tp, green, 'o', '-');
ylim(axD, [2700 3850]);
add_pair_stars_(axD, xDiv, stats.pairwise(2), 1, green);
title(axD, "T-half during maturation");
ylabel(axD, "T-half (ms)");

axE = nexttile(tl);
hold(axE, 'on');
hNB = plot_dev_line_(axE, xDiv, S.NB_dur36well3Tp, blue, 'o', '-');
hIntv = plot_dev_line_(axE, xDiv, S.Intv_dur36well3Tp, red, 's', '-');
ylim(axE, [0 7000]);
yticks(axE, 0:1000:7000);
add_pair_stars_at_(axE, xDiv, stats.pairwise(4), 6300, red);
add_pair_stars_at_(axE, xDiv, stats.pairwise(3), 2300, blue);
lgdE = legend(axE, [hNB, hIntv], {'NB', 'NB-Intv'}, 'Box', 'on');
place_legend_in_axes_(axE, lgdE, 0.58, 0.42);
title(axE, "NB and NB-Intv durations");
ylabel(axE, "Duration (ms)");
hold(axE, 'off');

axF = nexttile(tl);
yyaxis(axF, 'left');
hT = plot_dev_line_(axF, xDiv, S.T_period36well3Tp, green, 'o', '-');
ylim(axF, [4000 8000]);
yticks(axF, 4000:500:8000);
ylabel(axF, "Network-burst period T (ms)");
axF.YColor = green;
add_pair_stars_at_(axF, xDiv, stats.pairwise(5), 7400, green);
yyaxis(axF, 'right');
hFrac = plot_dev_line_(axF, xDiv, S.NB_fraction36well3Tp, blue, 's', '-');
ylim(axF, [0 45]);
yticks(axF, 0:5:45);
ylabel(axF, "NB fraction (%)");
axF.YColor = blue;
add_pair_stars_at_(axF, xDiv, stats.pairwise(6), 8.5, blue);
yyaxis(axF, 'left');
title(axF, "Network-burst period and NB fraction");
lgdF = legend(axF, [hT, hFrac], {'T', 'NB fraction'}, 'Box', 'on');
place_legend_in_axes_(axF, lgdF, 0.06, 0.04);

axG = nexttile(tl);
[~, ~, ~] = plot_sortcol(S.Contribution36well3Tp, axG);
n1 = 63;
t1 = linspace(0, 1, n1)';
cmap1 = [t1, t1, ones(n1, 1)];
n2 = 67;
t2 = linspace(1, 0, n2)';
cmap2 = [ones(n2, 1), t2, t2];
n3 = 126;
cmap3 = repmat([1 0 0], n3, 1);
colormap(axG, [cmap1; cmap2; cmap3]);
colorbar(axG);
title(axG, "Channel contribution at 3 time points");
yticklabels(axG, divLabels);
xlabel(axG, "Channels in networks from 36 wells");

axH = nexttile(tl);
[~, ~, ~] = plot_sortcol(S.Sequence36well3Tp, axH);
N = 256;
n = N/2;
t = linspace(0, 1, n)';
cmap4 = [t t ones(n, 1)];
t = linspace(1, 0, n)';
cmap5 = [ones(n, 1) t t];
colormap(axH, [cmap4; cmap5]);
colorbar(axH);
title(axH, "Channel sequence at 3 time points");
yticklabels(axH, divLabels);
xlabel(axH, "Channels in networks from 36 wells");

set(findall(fig, 'Type', 'axes'), ...
    'FontName', 'Arial', ...
    'FontSize', 10, ...
    'LineWidth', 1);
axF.YAxis(1).Color = green;
axF.YAxis(2).Color = blue;

drawnow;
label_panels({axA, axB, axC, axD, axE, axF, axG, axH}, 'A':'H');

drawnow;
previewDir = fullfile(fileparts(projectRoot), 'Project_records', ...
    'fig6_cycle_2026-12-22');
if ~isfolder(previewDir)
    mkdir(previewDir);
end
exportgraphics(fig, fullfile(previewDir, 'candidate_Figure_6_cycle_v2.tif'), ...
    'Resolution', 600);
exportgraphics(fig, fullfile(projectRoot, 'figures', 'Figure_6AnalysisDevNB.tif'), ...
    'Resolution', 600);
close(fig);

function style_pairs_bar_(ax, h, divLabels)
    set(h.err, 'LineStyle', 'none');
    box(ax, 'off');
    xticklabels(ax, divLabels);
    h.legend.Box = 'on';
end

function place_legend_in_axes_(ax, lgd, xFrac, yFrac)
    drawnow;
    ax.Units = 'normalized';
    p = ax.InnerPosition;
    lgd.Units = 'normalized';
    lgd.Location = 'none';
    lgd.Position = [p(1) + xFrac * p(3), p(2) + yFrac * p(4), 0.24 * p(3), 0.11 * p(4)];
end

function h = plot_dev_line_(ax, xDiv, M, color, marker, lineStyle)
    mu = mean(M, 2, 'omitnan');
    sem = std(M, 0, 2, 'omitnan') ./ sqrt(sum(isfinite(M), 2));
    hold(ax, 'on');
    h = errorbar(ax, xDiv, mu, sem, ...
        'Color', color, ...
        'LineStyle', lineStyle, ...
        'Marker', marker, ...
        'MarkerFaceColor', color, ...
        'MarkerSize', 6, ...
        'LineWidth', 1.5, ...
        'CapSize', 6);
    xlim(ax, [27.5 36.5]);
    xticks(ax, xDiv);
    xticklabels(ax, ["DIV29" "DIV32" "DIV35"]);
end

function add_pair_stars_(ax, xDiv, pairStats, layer, color)
    yl = ylim(ax);
    yr = yl(2) - yl(1);
    if yr <= 0
        yr = 1;
    end
    yBase = yl(1) + 0.78 * yr + (layer - 1) * 0.09 * yr;
    add_pair_stars_at_(ax, xDiv, pairStats, yBase, color);
end

function add_pair_stars_at_(ax, xDiv, pairStats, yBase, color)
    yl = ylim(ax);
    yr = yl(2) - yl(1);
    if yr <= 0
        yr = 1;
    end
    yTxt = yBase + 0.012 * yr;
    pairs = [1 2; 2 3];
    for i = 1:2
        p = pairStats.pBonf(i);
        if ~isfinite(p)
            continue
        end
        x1 = xDiv(pairs(i, 1)) + 0.25;
        x2 = xDiv(pairs(i, 2)) - 0.25;
        plot(ax, [x1 x2], [yBase yBase], '-', 'Color', color, ...
            'LineWidth', 1, 'HandleVisibility', 'off');
        text(ax, mean([x1 x2]), yTxt, sigstar(p), ...
            'Color', color, ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'bottom', ...
            'FontSize', 10, ...
            'HandleVisibility', 'off');
    end
end
