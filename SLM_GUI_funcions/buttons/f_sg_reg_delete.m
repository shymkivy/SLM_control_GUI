function f_sg_reg_delete(app)
% Delete region: remove it from the SLM in use (its regions_use). Its geometry and params stay in the
% store (other SLMs may use it; Add region with the same name brings it back). Marked GUI-edited.

reg_name = app.SelectRegionDropDown.Value;
names = {app.region_list.reg_name};
if ~any(strcmpi(reg_name, names))
    disp('Delete did not work'); return
end
if numel(names) == 1
    fprintf('Delete region: ''%s'' is the only region of %s; not deleted\n', reg_name, app.SLM_ops.SLM_type);
    return
end

regions_use = app.SLM_ops.SLM_params_use.regions_use;
if isempty(regions_use)                                 % empty = every region: make it explicit
    regions_use = {app.SLM_ops.region_list.reg_name};
end
f_sg_set_slm_field(app, 'regions_use', regions_use(~strcmpi(regions_use, reg_name)));
f_sg_load_region_list(app);
f_sg_reg_update(app);
fprintf('Region ''%s'' removed from %s (Add region with this name restores it)\n', reg_name, app.SLM_ops.SLM_type);
if ismember(lower(reg_name), app.SLM_ops.ops_keys.region)
    fprintf('Delete region: ''%s'' is defined in the ops files: it comes back at the next start (change f_SLM_local_ops.m to drop it)\n', reg_name);
end
f_sg_state_autosave(app);

end
