function measure = f_sg_spot_measure(app)
% The Spot measure dropdown (XYZ patterns tab) as f_sg_pwo_model's measure: 'disk' (Disk, f_sg_simulate_intensity) or
% 'field' (Centre field); Estimate intensity and Phases + weights use it. No dropdown (older .mlapp) = 'disk';
% any other value is an error, not a silent Disk.
measure = 'disk';
if ~isprop(app, 'SpotMeasureDropDown')
    return
end
val = app.SpotMeasureDropDown.Value;
if ~ischar(val) || ~any(strcmp(val, {'Disk', 'Centre field'}))   % an empty dropdown's Value is {}
    error('Spot measure dropdown: no valid choice (Disk or Centre field): check its Items');
end
if strcmp(val, 'Centre field')
    measure = 'field';
end
end
