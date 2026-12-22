%LABEL_PANELS Add manuscript panel letters (A, B, C, ...) to a figure.
%
%   hts = label_panels(objs)
%   hts = label_panels(objs, letters)
%   hts = label_panels(objs, letters, tiles)
%
% INPUT
%   objs    : cell array of axes, heatmap, or nested tiledlayout handles
%   letters : panel letters, e.g. 'A':'L' (default: A, B, C, ...)
%   tiles   : optional parent-layout tile indices, one per object.
%             Use this when a panel spans tiles or is a nested layout.
%
% OUTPUT
%   hts     : annotation handles
%
% EXAMPLE
%   % Regular 4-by-3 tiledlayout (Figure 1):
%   label_panels({ax1, h2, ax3, ...}, 'A':'L');
%
%   % Nested layout / spanned tiles (Figure 2):
%   label_panels({ax1, ax2, ax3, ax4, ax5, tlF, ax8, ax9, ax11, ax12}, ...
%       'A':'J', [1 2 4 5 6 7 8 9 11 12]);
%
% Placement (same rule for every manuscript figure):
%   x = leftmost plot-box in the column minus (12 pt letter + 18 pt gap)
%   y = row title baseline (fallback: plot-box top)
% Letters in one column share x; letters in one row share y.
%
% Style is fixed:
%   FontName   Arial
%   FontWeight bold
%   FontSize   12
%   Color      black
%
% This helper is the manuscript standard for Figures 1-8. Do not place
% letters by hand or with per-figure pixel offsets. Call it after titles,
% fonts, and colorbars are finalized. Prefer this over label_panel for
% any figure with more than one panel.

function hts = label_panels(objs, letters, tiles)

    if nargin < 1
        error('label_panels:NotEnoughInputs', 'Usage: label_panels(objs, letters, tiles)');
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

    if nargin < 3
        tiles = [];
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
    tileIdx = nan(n, 1);
    titleBottom = nan(n, 1);
    for i = 1:n
        [lefts(i), bottoms(i), ~, heights(i)] = panel_box_figure_norm_(objs{i}, fig);
        tileIdx(i) = local_tile_index_(objs{i});
        [~, titleBottom(i)] = title_box_figure_norm_(objs{i}, fig);
    end
    tops = bottoms + heights;

    if ~isempty(tiles)
        tiles = tiles(:);
        if numel(tiles) ~= n
            error('label_panels:TileSizeMismatch', 'tiles must have one index per object.');
        end
        tileIdx = tiles;
    end

    tl = parent_tiledlayout_(fig, objs{1});
    [rows, cols, nRows, nCols] = infer_panel_grid_(tileIdx, lefts, tops, tl);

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
        % Use the leftmost plot box in the column so square / axis-image
        % panels cannot pull letters toward the y-axis of wider plots.
        colX(c) = min(lefts(idx)) - xPad;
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

function tl = parent_tiledlayout_(fig, obj)
    tl = [];
    layouts = findall(fig, 'Type', 'tiledlayout');
    for k = 1:numel(layouts)
        if isequal(layouts(k).Parent, fig)
            tl = layouts(k);
            return
        end
    end
    tl = ancestor(obj, 'matlab.graphics.layout.TiledChartLayout');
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
    figPix = getpixelposition(fig);

    if isa(obj, 'matlab.graphics.layout.TiledChartLayout') ...
            && isprop(obj, 'Title') && isgraphics(obj.Title) && ~isempty(obj.Title.String)
        t = obj.Title;
        layPix = getpixelposition(obj, true);
        if isprop(t, 'Extent')
            oldU = t.Units;
            t.Units = 'pixels';
            ext = t.Extent;
            t.Units = oldU;
            tLeft = (layPix(1) + ext(1)) / figPix(3);
            tBottom = (layPix(2) + ext(2)) / figPix(4);
        else
            % TiledChartLayout titles have no Extent; use the layout top.
            tLeft = layPix(1) / figPix(3);
            tBottom = (layPix(2) + layPix(4)) / figPix(4);
        end
        return
    end

    ax = panel_axes_(obj);
    if isempty(ax) || ~isprop(ax, 'Title') || ~isgraphics(ax.Title)
        return
    end
    t = ax.Title;
    if isempty(t.String)
        return
    end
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
    if isa(obj, 'matlab.graphics.layout.TiledChartLayout')
        ax = top_left_axes_in_layout_(obj);
        return
    end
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

function ax = top_left_axes_in_layout_(tl)
    ax = [];
    kids = findall(tl, 'Type', 'axes');
    if isempty(kids)
        return
    end
    bestScore = Inf;
    for k = 1:numel(kids)
        pix = getpixelposition(kids(k), true);
        % Prefer the top-most, then left-most axes (figure y grows upward).
        score = -pix(2) * 1e6 + pix(1);
        if score < bestScore
            bestScore = score;
            ax = kids(k);
        end
    end
end

function [left, bottom, width, height] = panel_box_figure_norm_(obj, fig)
    figPix = getpixelposition(fig);
    if any(figPix(3:4) <= 0)
        error('label_panels:InvalidFigureSize', 'Figure pixel size is invalid.');
    end

    if isa(obj, 'matlab.graphics.layout.TiledChartLayout')
        ax = top_left_axes_in_layout_(obj);
        if ~isempty(ax)
            pix = getpixelposition(ax, true);
        else
            pix = getpixelposition(obj, true);
        end
    else
        pix = getpixelposition(obj, true);
    end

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
