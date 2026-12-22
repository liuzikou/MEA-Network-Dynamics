projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(projectRoot, 'src', 'visualization'));
%% ===== Load data =====
load(fullfile(projectRoot, 'results', 'AnalysisDevSync.mat'));

%% ===== draw figure =====
fig = figure('Visible', 'off');

row = 2;
col = 2;
fig.Units = 'inches';
fig.Position = [1, 1, 4684/600, 3887/600];
divLabels = ["DIV21" "DIV28" "DIV29" "DIV32" "DIV35"];

tl = tiledlayout(fig,row,col,'TileSpacing','compact','Padding','compact');
    
    nexttile(tl);
        ax1 = bar_scatter_line(Sp_rate_mean);
        title(ax1,"Well-level MSR in development");
        ylim(ax1,[0 30]);
        ylabel(ax1,"Mean spike rate (Hz)");
        xticklabels(ax1, divLabels);
    nexttile(tl);
        ax2 = bar_scatter_line(Sp_amp_mean);
        title(ax2,"Well-level MSA in development");
        ylim(ax2,[0 20]);
        ylabel(ax2,"Mean spike amplitude (\muV)");
        xticklabels(ax2, divLabels);
    nexttile(tl);
        ax3 = bar_scatter_line(sync_chn_count);
        title(ax3,"Sync-channel count in development");
        ylim(ax3,[0 15]);
        yline(ax3,12,"k:");
        yticks(ax3,0:2:12);
        ylabel(ax3,"Sync-channel count");
        xticklabels(ax3, divLabels);
    nexttile(tl);
        ax4 = bar_scatter_line(sync_mean);
        title(ax4,"Sync-mean in development");
        ylim(ax4,[0 1.2]);
        yticks(ax4,0:0.2:1.2);
        ylabel(ax4,"Sync-mean");
        yline(ax4,1,"k:");
        xticklabels(ax4, divLabels);

 set(findall(fig,'Type','axes'), ...
'FontName','Arial', ...
'FontSize',10, ...
'LineWidth',1);

drawnow;
label_panels({ax1, ax2, ax3, ax4}, 'A':'D');
drawnow;

previewDir = fullfile(fileparts(projectRoot), 'Project_records', ...
    'fig34578_layout_2026-12-22');
if ~isfolder(previewDir)
    mkdir(previewDir);
end
exportgraphics(fig, fullfile(previewDir, 'candidate_Figure_5AnalysisDevSync.tif'), ...
    'Resolution', 600);
exportgraphics(fig, fullfile(projectRoot, 'figures', 'Figure_5AnalysisDevSync.tif'), ...
    'Resolution', 600);
close(fig);