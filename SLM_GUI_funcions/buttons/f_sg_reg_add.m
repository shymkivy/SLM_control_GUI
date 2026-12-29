function f_sg_reg_add(app)
% Add region: the editor's region (name + geometry) to the store and to the SLM in use (its regions_use),
% with the editor's params for this SLM + objective if it has none yet (existing params are kept: edit
% them and press Save region). Saved automatically (f_sg_state_autosave; additions only).

[region1, reg_params] = f_sg_reg_read(app);
t = f_sg_default_templates();

if any(strcmpi(region1.reg_name, {app.region_list.reg_name}))
    fprintf('Add region: ''%s'' is already a region of %s (Save region changes it)\n', region1.reg_name, app.SLM_ops.SLM_type);
    return
end

% geometry (store, shared by every SLM using this name) + this SLM's regions_use
app.SLM_ops.region_list = f_sg_merge_entries(app.SLM_ops.region_list, region1, t.keys.region, t.region);
f_sg_mark_edited(app, 'region', region1.reg_name);
regions_use = app.SLM_ops.SLM_params_use.regions_use;
if ~isempty(regions_use)                                % empty = every region: nothing to add
    f_sg_set_slm_field(app, 'regions_use', [regions_use(:)', {region1.reg_name}]);
end
f_sg_load_region_list(app);
app.SelectRegionDropDown.Value = region1.reg_name;
app.CurrentregionDropDown.Value = region1.reg_name;

% params for this SLM + objective: added if none (kept if the store already has them)
if any(f_sg_get_reg_params_idx(app, region1.reg_name))
    fprintf('Add region: ''%s'' already has params for %s / %s: kept (edit + Save region to change)\n', ...
        region1.reg_name, app.SLMtypeDropDown.Value, app.ObjectiveDropDown.Value);
else
    app.region_obj_params = f_sg_merge_entries(app.region_obj_params, reg_params, t.keys.region_params, t.region_params);
    f_sg_mark_edited(app, 'region_params', {reg_params.SLM_name, reg_params.obj_name, reg_params.reg_name});
end

f_sg_reg_load_corrections(app, f_sg_get_reg_params_idx(app, region1.reg_name));
f_sg_reg_update(app);
f_sg_state_autosave(app);

end
