function f_sg_params_SLM_type(app)
% SLM type dropdown: switch the GUI to another SLM (SDK, LUT, size, buffers, regions, corrections).
% If the SLM was active, the old one is closed and the new one activated.

old_ops = app.SLM_ops;
old_type = old_ops.SLM_type;
new_type = app.SLMtypeDropDown.Value;
if strcmpi(new_type, old_type)
    return
end

was_on = app.SLM_ops.sdkObj.SDK_created;

if was_on
    f_SLM_update(app.SLM_ops, app.SLM_blank_pointer);        % blank the old SLM before closing it
    app.SLM_ops = f_SLM_close(app.SLM_ops);
    if ~app.SLM_ops.sdkObj.SDK_created
        app.ActivateSLMLamp.Color = [0.80,0.80,0.80]; %[0.00,1.00,0.00];
        app.ActivateSLMButton.Value = 0;
    end
end

%% new SLM params (its store entry): SDK, LUT and size read SLM_params_use (f_SLM_initialize, f_sg_set_lut)
SLM_params = app.SLM_ops.SLM_params(strcmpi({app.SLM_ops.SLM_params.SLM_name}, new_type));
app.SLM_ops.SLM_type = new_type;
app.SLM_ops.SLM_params_use = SLM_params;

f_sg_lut_load_list(app);
f_sg_set_lut(app);
f_sg_wfc_load_list(app);           % this SLM's WFC (loaded with the calibrations below)

% SDK object of the new SLM, not started yet (its height/width size everything below).
% If it can't be made (SDK dir / LUT missing), nothing else has changed: go back to the old SLM
try
    if strcmpi(app.SLM_ops.SLM_params_use.SDK_ver, '4851')
        app.SLM_ops.sdkObj = sdk4851(app.SLM_ops.SLM_params_use);
    elseif strcmpi(app.SLM_ops.SLM_params_use.SDK_ver, '4857')
        app.SLM_ops.sdkObj = sdk4857(app.SLM_ops.SLM_params_use);
    else
        error('no SDK class for SDK_ver ''%s''', app.SLM_ops.SLM_params_use.SDK_ver);
    end
catch err
    fprintf('SLM switch to %s failed: %s\nStaying on %s\n', new_type, err.message, old_type);
    app.SLM_ops = old_ops;
    app.SLMtypeDropDown.Value = old_type;
    f_sg_set_lut(app);
    if was_on
        f_sg_slm_activate(app);
    end
    return
end

%% SLM in use + its region view; region params stay in the store (every SLM, edits kept)
f_sg_select_slm(app, new_type);

%%
f_sg_load_calibration(app);
f_sg_reg_update(app);

%% buffers for the new size; what was shown belongs to the old SLM
app.GUI_buffer.current_SLM_coord = [];
app.GUI_buffer.current_region = [];
app.GUI_buffer.current_holo_phase = [];
app.GUI_buffer.current_AO_phase = [];
app.GUI_buffer.current_holo_phase_corr = [];
app.GUI_buffer.current_SLM_phase = [];
app.GUI_buffer.current_SLM_phase_corr = [];
app.GUI_buffer.current_SLM_phase_corr_lut = [];
f_sg_init_slm_buffers(app);
f_sg_pat_update(app);                   % Current region list of the new SLM
f_sg_update_all_corrections(app);

fprintf('SLM type: %s (%dx%d, SDK %s, LUT %s)\n', new_type, app.SLM_ops.sdkObj.height, app.SLM_ops.sdkObj.width, ...
    app.SLM_ops.SLM_params_use.SDK_ver, app.SLM_ops.SLM_params_use.lut_fname);

%%
if was_on
    f_sg_slm_activate(app);
end

end

function f_sg_slm_activate(app)
% as the Activate button, then blank (known state); not with a placeholder LUT (f_sg_set_lut)
if isfield(app.SLM_ops, 'lut_missing') && app.SLM_ops.lut_missing
    fprintf('%s not re-activated: its configured LUT was not found; pick a LUT, then Activate\n', app.SLM_ops.SLM_type);
    return
end
app.SLM_ops = f_SLM_initialize(app.SLM_ops);
if app.SLM_ops.sdkObj.SDK_created
    app.ActivateSLMLamp.Color = [0.00,1.00,0.00];
    app.ActivateSLMButton.Value = 1;
    f_sg_button_blank_display(app);
end
end
