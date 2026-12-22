% Draw the eight manuscript figures from saved results.
% This entry does not read the raw recordings in data/.

repoRoot = fileparts(mfilename('fullpath'));
steps = { ...
    'plot_Fig1_LoDA_sync.m',            fullfile(repoRoot, 'figures', 'Figure_1_LoDA_sync.tif'); ...
    'plot_Fig2_NBP_SW_NBST.m',          fullfile(repoRoot, 'figures', 'Figure_2_NBP_SW_NBST.tif'); ...
    'plot_Fig3AMethodValidationSync.m', fullfile(repoRoot, 'figures', 'Figure_3MethodValidationSync.tif'); ...
    'plot_Fig4MethodValidationNB.m',    fullfile(repoRoot, 'figures', 'Figure_4MethodValidationNB.tif'); ...
    'plot_Fig5AnalysisDevSync.m',       fullfile(repoRoot, 'figures', 'Figure_5AnalysisDevSync.tif'); ...
    'plot_Fig6AnalysisDevNB.m',         fullfile(repoRoot, 'figures', 'Figure_6AnalysisDevNB.tif'); ...
    'plot_Fig7AnalysisStimSyncNB.m',    fullfile(repoRoot, 'figures', 'Figure_7AnalysisStimSyncNB.tif'); ...
    'plot_Fig8AnalysisStimNBST.m',      fullfile(repoRoot, 'figures', 'Figure_8AnalysisStimNBST.tif')};

figuresDir = fullfile(repoRoot, 'figures');
if ~isfolder(figuresDir)
    mkdir(figuresDir);
end

for i = 1:size(steps, 1)
    scriptName = steps{i, 1};
    expectedOut = steps{i, 2};
    scriptPath = fullfile(repoRoot, 'scripts', scriptName);
    fprintf('Figure step %d/%d: %s\n', i, size(steps, 1), scriptName);
    if ~isfile(scriptPath)
        error('run_all_figures:MissingScript', 'Missing script: %s', scriptPath);
    end
    try
        run_isolated_script_(scriptPath);
    catch ME
        error('run_all_figures:StepFailed', ...
            'Figure export failed at step %d (%s): %s', i, scriptName, ME.message);
    end
    if ~isfile(expectedOut)
        error('run_all_figures:MissingOutput', ...
            'Step %d (%s) did not write %s', i, scriptName, expectedOut);
    end
end

tifFiles = dir(fullfile(figuresDir, '*.tif'));
if numel(tifFiles) ~= 8
    error('run_all_figures:UnexpectedFigures', ...
        'figures/ should contain exactly 8 TIFF files, found %d.', numel(tifFiles));
end

fprintf('All figure steps completed.\n');

function run_isolated_script_(scriptPath)
    run(scriptPath);
end
