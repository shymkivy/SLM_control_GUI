function use = f_sg_pwo_selected(app)
% true when the PW optimizer dropdown says 'Phases + weights' (the Optimize W_est buttons then run f_sg_pwo_table);
% no dropdown (older .mlapp) = Classic; any other value is an error, not a silent Classic. Classic measures spots by
% Disk only (its loop is MATLAB's, unchanged): with Spot measure = Centre field it is refused.
use = false;
if isprop(app, 'PWOptimizerDropDown')
    val = app.PWOptimizerDropDown.Value;
    if ~ischar(val) || ~any(strcmp(val, {'Classic (MATLAB)', 'Phases + weights'}))   % an empty dropdown's Value is {}
        error('PW optimizer dropdown: no valid choice (Classic (MATLAB) or Phases + weights): check its Items');
    end
    use = strcmp(val, 'Phases + weights');
end
if ~use && strcmp(f_sg_spot_measure(app), 'field')
    error('Classic (MATLAB) measures spots by Disk only: set Spot measure to Disk, or use Phases + weights');
end
end
