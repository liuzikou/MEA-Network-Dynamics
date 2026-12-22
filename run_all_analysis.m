% Run the manuscript analysis pipeline from the three input MAT files.
% Each step is isolated so that load/clear in one script cannot affect the next.

repoRoot = fileparts(mfilename('fullpath'));
steps = { ...
    'example_LoDA_sync.m',              fullfile(repoRoot, 'results', 'LoDA_sync_example.mat'); ...
    'example_NB_SW_ST.m',               fullfile(repoRoot, 'results', 'NBP_SW_ST_example.mat'); ...
    'MethodValidationSync52wells.m',    fullfile(repoRoot, 'results', 'MethodValidationA52wells.mat'); ...
    'MethodValidationNB36wells.m',      fullfile(repoRoot, 'results', 'MethodValidationB36wells.mat'); ...
    'MethodValidationNB36wells5min.m',  fullfile(repoRoot, 'results', 'MethodValidationC36wells5min.mat'); ...
    'Analysis_dev_sync.m',              fullfile(repoRoot, 'results', 'AnalysisDevSync.mat'); ...
    'Analysis_dev_NBST.m',              fullfile(repoRoot, 'results', 'AnalysisDevNB.mat'); ...
    'stats_Fig6_cycle.m',               fullfile(repoRoot, 'results', 'statistics', 'AnalysisDevNB', 'AnalysisDevNB_stats.mat'); ...
    'Analysis_stim_sync_NB.m',          fullfile(repoRoot, 'results', 'AnalysisStimSyncNB.mat'); ...
    'Analysis_stim_NBST.m',             fullfile(repoRoot, 'results', 'AnalysisStimNBST.mat')};

requiredInputs = { ...
    fullfile(repoRoot, 'data', 'data_dev.mat'), ...
    fullfile(repoRoot, 'data', 'data_stim_pre.mat'), ...
    fullfile(repoRoot, 'data', 'data_stim_post.mat')};
for i = 1:numel(requiredInputs)
    if ~isfile(requiredInputs{i})
        error('run_all_analysis:MissingInput', 'Missing input file: %s', requiredInputs{i});
    end
end

resultsDir = fullfile(repoRoot, 'results');
if ~isfolder(resultsDir)
    mkdir(resultsDir);
end

for i = 1:size(steps, 1)
    scriptName = steps{i, 1};
    expectedOut = steps{i, 2};
    scriptPath = fullfile(repoRoot, 'scripts', scriptName);
    fprintf('Analysis step %d/%d: %s\n', i, size(steps, 1), scriptName);
    if ~isfile(scriptPath)
        error('run_all_analysis:MissingScript', 'Missing script: %s', scriptPath);
    end
    try
        run_isolated_script_(scriptPath);
    catch ME
        error('run_all_analysis:StepFailed', ...
            'Analysis failed at step %d (%s): %s', i, scriptName, ME.message);
    end
    if ~isfile(expectedOut)
        error('run_all_analysis:MissingOutput', ...
            'Step %d (%s) did not write %s', i, scriptName, expectedOut);
    end
end

statsDir = fullfile(repoRoot, 'results', 'statistics', 'AnalysisDevNB');
statsFiles = { ...
    'AnalysisDevNB_stats.mat', ...
    'AnalysisDevNB_summary.csv', ...
    'AnalysisDevNB_anova.csv', ...
    'AnalysisDevNB_pairwise.csv'};
for i = 1:numel(statsFiles)
    statsPath = fullfile(statsDir, statsFiles{i});
    if ~isfile(statsPath)
        error('run_all_analysis:MissingStats', 'Missing Figure 6 statistics file: %s', statsPath);
    end
end

fprintf('All analysis steps completed.\n');

function run_isolated_script_(scriptPath)
    run(scriptPath);
end
