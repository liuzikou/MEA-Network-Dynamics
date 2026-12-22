%PLACE_COLORBAR_LABEL Put a vertical colorbar label clear of the tick numbers.
%
%   place_colorbar_label(c)
%
% Places the label just to the right of the tick numbers, using pixel
% measurements so the gap follows canvas size. The label stays nearer
% the first-column colorbar and leaves room before the next panel.

function place_colorbar_label(c)

    if nargin < 1 || ~isgraphics(c)
        error('place_colorbar_label:InvalidColorbar', 'c must be a colorbar handle.');
    end

    drawnow;

    tickStrs = string(c.TickLabels);
    tickStrs = tickStrs(tickStrs ~= "");
    tickFromValues = string(compose('%g', c.Ticks(:)));
    if isempty(tickStrs)
        tickStrs = tickFromValues;
    else
        tickStrs = [tickStrs(:); tickFromValues(:)];
    end
    maxChars = max(strlength(tickStrs));
    if isempty(maxChars) || maxChars < 1
        maxChars = 1;
    end

    fig = ancestor(c, 'figure');
    cbPix = getpixelposition(c, true);
    figPix = getpixelposition(fig);
    oldFigUnits = fig.Units;
    fig.Units = 'inches';
    figW = fig.Position(3);
    fig.Units = oldFigUnits;
    pxPerPt = (figPix(3) / figW) / 72;

    tickPad = 3 * pxPerPt;
    tickW = double(maxChars) * c.FontSize * 0.62 * pxPerPt;
    gap = 5 * pxPerPt;
    halfThick = 0.58 * c.Label.FontSize * pxPerPt;
    centerFromCbLeft = cbPix(3) + tickPad + tickW + gap + halfThick;
    xNorm = centerFromCbLeft / max(cbPix(3), eps);

    c.Label.Units = 'normalized';
    c.Label.Position = [xNorm, 0.5, 0];
    c.Label.Rotation = 270;
    c.Label.VerticalAlignment = 'middle';
    c.Label.HorizontalAlignment = 'center';
end
