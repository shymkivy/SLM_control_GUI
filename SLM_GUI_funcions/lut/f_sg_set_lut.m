function f_sg_set_lut(app)
% LUT dropdown <- the SLM's LUT: lut_fname (global LUT), or for an OverDrive SLM (is_OD) its regional init LUT
% init_lut_fname (also put in lut_fname, which names the corrections folder; the OD SDK ignores it).
% Not in the LUT folder: no silent switch to linear. A placeholder only lets the SDK object be made (size);
% lut_missing = 1 makes Activate refuse until a LUT is picked in the dropdown (f_sg_lut_update_list)

SLM_params = app.SLM_ops.SLM_params_use;
is_OD = isfield(SLM_params, 'is_OD') && SLM_params.is_OD;
if is_OD
    fld = 'init_lut_fname';
else
    fld = 'lut_fname';
end
% configured name from the store entry (the placeholder only ever goes to SLM_params_use, so a second call still sees it missing)
store = app.SLM_ops.SLM_params(strcmpi({app.SLM_ops.SLM_params.SLM_name}, SLM_params.SLM_name));
if isempty(store)
    store = SLM_params;
end
fname = '';
if isfield(store, fld) && ~isempty(store(1).(fld))
    fname = store(1).(fld);
end

items = app.LUTDropDown.Items;
idx = find(strcmpi(fname, items), 1);
if ~isempty(fname) && ~isempty(idx)
    app.LUTDropDown.Value = items{idx};
    SLM_params.(fld) = items{idx};          % replaces a placeholder left from an earlier call
    app.SLM_ops.lut_missing = 0;
    app.LUTDropDown.BackgroundColor = [0.96 0.96 0.96];
else
    if is_OD
        ph = items(endsWith(items, '.txt', 'IgnoreCase', true));
    else
        ph = items(strcmpi(items, 'linear.lut'));
    end
    if isempty(ph)
        error('%s: %s ''%s'' is not in the LUT folder %s, and no placeholder LUT is there either', ...
            SLM_params.SLM_name, fld, fname, app.SLM_ops.lut_dir);
    end
    msg = sprintf('%s: %s ''%s'' is not in the LUT folder %s. The SLM will not activate until you pick a LUT in the LUT dropdown.', ...
        SLM_params.SLM_name, fld, fname, app.SLM_ops.lut_dir);
    warning(msg); %#ok<SPWRN>
    try
        uialert(app.UIFigure, msg, 'LUT not found');
    catch
    end
    fname = ph{1};                      % placeholder for the SDK object only; never activated with it
    SLM_params.(fld) = fname;
    app.LUTDropDown.Value = fname;
    app.SLM_ops.lut_missing = 1;
    app.LUTDropDown.BackgroundColor = [1.00 0.60 0.60];
end
if is_OD
    SLM_params.lut_fname = SLM_params.init_lut_fname;
    app.LUTDropDown.Tooltip = 'OverDrive SLM: regional init LUT (.txt). Changing it while active re-loads it (Load_overdrive_LUT_file); corrections are listed from <init LUT>_correction. Red = the configured LUT was not found: pick one before Activate';
else
    app.LUTDropDown.Tooltip = 'Global LUT loaded to the SLM hardware (live when active); corrections are listed from <LUT>_correction. Red = the configured LUT was not found: pick one before Activate';
end

app.SLM_ops.SLM_params_use = SLM_params;

end
