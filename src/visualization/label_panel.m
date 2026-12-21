%LABEL_PANEL Add one manuscript panel letter at the top-left.
%
%   ht = label_panel(obj, letter)
%
% For multi-panel figures, call label_panels so letters share one grid
% and keep the same Arial bold 12 pt style.

function ht = label_panel(obj, letter, varargin)
    if nargin < 2
        error('label_panel:NotEnoughInputs', 'Usage: label_panel(obj, letter)');
    end
    hts = label_panels({obj}, {letter});
    ht = hts(1);
end
