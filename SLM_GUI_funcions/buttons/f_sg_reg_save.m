function f_sg_reg_save(app)
% Save region: the editor's geometry (store region_list, shared by every SLM using it) and its params
% for this SLM + objective (store region_obj_params, added if new), saved automatically (f_sg_state_autosave; an ops region / params: until the GUI closes, said).
% Also the LUT-correction / AO dropdown callbacks.

[reg_list, reg_params] = f_sg_reg_read(app);

current_reg_name = app.SelectRegionDropDown.Value;
if ~strcmpi(reg_list.reg_name, current_reg_name)
    fprintf('Save region: the name field (''%s'') differs from the selected region (''%s''); to make a new region use Add region. Nothing saved\n', ...
        reg_list.reg_name, current_reg_name);
    return
end

% geometry: store + view
t = f_sg_default_templates();
app.SLM_ops.region_list = f_sg_merge_entries(app.SLM_ops.region_list, reg_list, t.keys.region, t.region);
f_sg_mark_edited(app, 'region', reg_list.reg_name);
sel = app.SelectRegionDropDown.Value;
f_sg_load_region_list(app);
app.SelectRegionDropDown.Value = sel;

% params of this SLM + objective + region (derived data reloaded below)
reg_params_idx = f_sg_get_reg_params_idx(app, current_reg_name);
if ~sum(reg_params_idx)
    disp('Adding new reg params');
end
app.region_obj_params = f_sg_merge_entries(app.region_obj_params, reg_params, t.keys.region_params, t.region_params);
f_sg_mark_edited(app, 'region_params', {reg_params.SLM_name, reg_params.obj_name, reg_params.reg_name});

% to load new lut xyz and ao
reg_params_idx = f_sg_get_reg_params_idx(app, current_reg_name);
f_sg_reg_load_corrections(app, reg_params_idx);
f_sg_reg_update(app);
key = lower(strjoin({reg_params.SLM_name, reg_params.obj_name, reg_params.reg_name}, '|'));
if ismember(lower(reg_list.reg_name), app.SLM_ops.ops_keys.region) || ismember(key, app.SLM_ops.ops_keys.region_params)
    fprintf('Save region: ''%s'' is defined in the ops files: this change lasts until the GUI closes (change f_SLM_local_ops.m to keep it)\n', ...
            reg_list.reg_name);
end
f_sg_state_autosave(app);

end
