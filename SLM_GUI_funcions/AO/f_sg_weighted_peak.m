function [idx, weighted] = f_sg_weighted_peak(values, weight, subtract_bg, bg)
% Weighted peak: max of bg + (values - bg).*weight. idx is linear into values.
%   weight       falls away from the preferred position; 1 everywhere -> plain max(values)
%   subtract_bg  0: weight the raw values (bg = 0); 1: weight only the signal above bg, so a high
%                background doesn't strengthen the weighting (AO_params.reg_subtract_bg)
%   bg           background for subtract_bg = 1; default median(values(:))
% AO weight regulariser: weight falls with |w| (f_sg_AO_analyze_scan); bead centre prior: weight
% falls with the distance from the window centre (f_get_PFS_deets_fast).

if nargin < 3 || isempty(subtract_bg)
    subtract_bg = 0;
end
if ~subtract_bg
    bg = 0;
elseif nargin < 4 || isempty(bg)
    bg = median(values(:));
end

weighted = bg + (values - bg).*weight;
[~, idx] = max(weighted(:));

end
