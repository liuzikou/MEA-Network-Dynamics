%LABEL_PANELS Add manuscript panel letters (A, B, C, ...) to a figure.
%
%   hts = label_panels(objs)
%   hts = label_panels(objs, letters)
%
% INPUT
%   objs    : cell array of axes or heatmap handles, in letter order
%   letters : panel letters, e.g. 'A':'L' (default: A, B, C, ...)
%
% OUTPUT
%   hts     : annotation handles
%
% EXAMPLE
%   % 4-by-3 tiledlayout, after all panels are drawn:
%   label_panels({ax1, h2, ax3, ...}, 'A':'L');
%
%   % 2-by-2 figure:
%   label_panels({ax1, ax2, ax3, ax4});
%
% Placement (same rule for every manuscript figure):
%   x = column plot-box left minus (12 pt letter + 18 pt gap)
%   y = row title baseline (fallback: plot-box top)
% Letters in one column share x; letters in one row share y.
%
% Style is fixed:
%   FontName   Arial
%   FontWeight bold
%   FontSize   12
%   Color      black
%
% Call after titles, fonts, and colorbars are finalized. Prefer this
% over label_panel for any figure with more than one panel.

function hts = label_panels(objs, letters)

    if nargin < 1
        error('label_panels:NotEnoughInputs', 'Usage: label_panels(objs, letters)');
    end

    objs = as_cell_(objs);
    n = numel(objs);

    if nargin < 2 || isempty(letters)
        letters = char('A' + (0:n-1));
    end
    letters = as_letter_cell_(letters);
    if numel(letters) ~= n
        error('label_panels:SizeMismatch', 'objs and letters must have the same length.');
    end

    for i = 1:n
        if ~isgraphics(objs{i})
            error('label_panels:InvalidObject', 'objs{%d} is not a valid graphics handle.', i);
        end
    end

    fig = ancestor(objs{1}, 'figure');
    if isempty(fig)
        error('label_panels:NoFigure', 'The objects must belong to a figure.');
    end

    style = panel_letter_style_();
    drawnow;

    lefts = zeros(n, 1);
    bottoms = zeros(n, 1);
    heights = zeros(n, 1);
    tiles = nan(n, 1);
    titleBottom = nan(n, 1);
    for i = 1:n
        [lefts(i), bottoms(i), ~, heights(i)] = inner_in_figure_norm_(objs{i}, fig);
        tiles(i) = local_tile_index_(objs{i});
        [~, titleBottom(i)] = title_box_figure_norm_(objs{i}, fig);
    end
    tops = bottoms + heights;

    tl = ancestor(objs{1}, 'matlab.graphics.layout.TiledChartLayout');
    [rows, cols, nRows, nCols] = infer_panel_grid_(tiles, lefts, tops, tl);

    anchorY = tops;
    hasTitle = ~isnan(titleBottom);
    anchorY(hasTitle) = titleBottom(hasTitle);

    origUnits = fig.Units;
    fig.Units = 'inches';
    figW = fig.Position(3);
    fig.Units = origUnits;
    xPad = (style.FontSize + style.GapPt) / 72 / figW;

    colX = zeros(nCols, 1);
    rowY = zeros(nRows, 1);
    for c = 1:nCols
        idx = (cols == c);
        colX(c) = median(lefts(idx)) - xPad;
    end
    for r = 1:nRows
        idx = (rows == r);
        rowY(r) = median(anchorY(idx));
    end

    hts = gobjects(n, 1);
    for i = 1:n
        x = max(0, colX(cols(i)));
        y = min(1 - style.BoxH, rowY(rows(i)));
        hts(i) = make_letter_(fig, x, y, letters{i}, style);
    end
end

function style = panel_letter_style_()
    style.FontName   = 'Arial';
    style.FontWeight = 'bold';
    style.FontSize   = 12;
    style.Color      = 'k';
    style.GapPt      = 18;
    style.BoxW       = 0.032;
    style.BoxH       = 0.028;
end

function objs = as_cell_(objs)
    if iscell(objs)
        objs = objs(:);
        return
    end
    tmp = cell(numel(objs), 1);
    for i = 1:numel(objs)
        tmp{i} = objs(i);
    end
    objs = tmp;
end

function letters = as_letter_cell_(letters)
    if isstring(letters)
        letters = cellstr(letters(:));
    elseif ischar(letters)
        letters = cellstr(num2cell(letters(:)));
    elseif iscell(letters)
        letters = letters(:);
    else
        error('label_panels:InvalidLetters', 'letters must be a char, string, or cell array.');
    end
end

function [rows, cols, nRows, nCols] = infer_panel_grid_(tiles, lefts, tops, tl)
    n = numel(lefts);
    if ~isempty(tl)
        nRows = tl.GridSize(1);
        nCols = tl.GridSize(2);
        rows = nan(n, 1);
        cols = nan(n, 1);
        for i = 1:n
            if ~isnan(tiles(i))
                rows(i) = ceil(tiles(i) / nCols);
                cols(i) = tiles(i) - (rows(i) - 1) * nCols;
            end
        end
        if ~any(isnan(rows)) && ~any(isnan(cols))
            return
        end
    end

    colCenters = unique_sorted_centers_(lefts);
    rowCenters = unique_sorted_centers_(tops);
    nCols = numel(colCenters);
    nRows = numel(rowCenters);
    rowCenters = flipud(rowCenters);
    cols = assign_nearest_(lefts, colCenters);
    rows = assign_nearest_(tops, rowCenters);
end

function centers = unique_sorted_centers_(values)
    values = values(:);
    sortedVals = sort(values);
    if isempty(sortedVals)
        centers = sortedVals;
        return
    end
    d = diff(sortedVals);
    typical = median(d(d > 0));
    if isempty(typical) || typical <= 0
        typical = max(d);
    end
    if isempty(typical) || typical <= 0
        centers = mean(sortedVals);
        return
    end
    splitAt = find(d > 0.4 * typical);
    edges = [0; splitAt; numel(sortedVals)];
    nG = numel(edges) - 1;
    centers = zeros(nG, 1);
    for g = 1:nG
        centers(g) = median(sortedVals(edges(g)+1 : edges(g+1)));
    end
end

function idx = assign_nearest_(values, centers)
    idx = zeros(size(values));
    for i = 1:numel(values)
        [~, idx(i)] = min(abs(centers - values(i)));
    end
end

function tileIndex = local_tile_index_(obj)
    tileIndex = NaN;
    if isprop(obj, 'Layout') && ~isempty(obj.Layout) && isprop(obj.Layout, 'Tile') ...
            && ~isempty(obj.Layout.Tile)
        tileIndex = obj.Layout.Tile;
    end
end

function [tLeft, tBottom] = title_box_figure_norm_(obj, fig)
    tLeft = NaN;
    tBottom = NaN;
    ax = panel_axes_(obj);
    if isempty(ax) || ~isprop(ax, 'Title') || ~isgraphics(ax.Title)
        return
    end
    t = ax.Title;
    if isempty(t.String)
        return
    end
    figPix = getpixelposition(fig);
    axPix = getpixelposition(ax, true);
    oldU = t.Units;
    t.Units = 'pixels';
    ext = t.Extent;
    t.Units = oldU;
    tLeft = (axPix(1) + ext(1)) / figPix(3);
    tBottom = (axPix(2) + ext(2)) / figPix(4);
end

function ax = panel_axes_(obj)
    if isa(obj, 'matlab.graphics.axis.Axes')
        ax = obj;
        return
    end
    ax = [];
    if isprop(obj, 'NodeChildren')
        ch = obj.NodeChildren;
        for k = 1:numel(ch)
            if isa(ch(k), 'matlab.graphics.axis.Axes')
                ax = ch(k);
                return
            end
        end
    end
end

function [left, bottom, width, height] = inner_in_figure_norm_(obj, fig)
    figPix = getpixelposition(fig);
    if any(figPix(3:4) <= 0)
        error('label_panels:InvalidFigureSize', 'Figure pixel size is invalid.');
    end
    pix = getpixelposition(obj, true);
    left   = pix(1) / figPix(3);
    bottom = pix(2) / figPix(4);
    width  = pix(3) / figPix(3);
    height = pix(4) / figPix(4);
end

function ht = make_letter_(fig, x, y, letter, style)
    if iscell(letter)
        letter = letter{1};
    end
    ht = annotation(fig, 'textbox', [x, y, style.BoxW, style.BoxH], ...
        'String', char(letter), ...
        'FitBoxToText', 'on', ...
        'EdgeColor', 'none', ...
        'Margin', 0, ...
        'FontName', style.FontName, ...
        'FontWeight', style.FontWeight, ...
        'FontSize', style.FontSize, ...
        'Color', style.Color, ...
        'HorizontalAlignment', 'left', ...
        'VerticalAlignment', 'bottom', ...
        'Interpreter', 'none');
end
