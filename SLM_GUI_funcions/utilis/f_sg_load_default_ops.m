function f_sg_load_default_ops(app)
% Startup: the config store = layer 1 (f_sg_default_templates) under layer 2 (f_SLM_default_ops), merged by
% key; then the SLM in use, its region view and the editor (MATLAB_CONFIG_LAYERS_PLAN.md)

%% store: every SLM / objective / region / region params, each entry complete
f_sg_initialize_default_regobj_params(app);
t = f_sg_default_templates();
ops = app.SLM_ops;
ops.SLM_params = f_sg_merge_entries([], ops.SLM_params, t.keys.SLM, t.SLM);
objectives = ops.default_objectives;                 % no objective list: the built-in one (as before)
if isfield(ops, 'objectives') && ~isempty(ops.objectives); objectives = ops.objectives; end
ops.objectives = f_sg_merge_entries([], objectives, t.keys.objective, t.objective);
region_list = ops.default_region_list;               % no region list: Full SLM (as before)
if isfield(ops, 'region_list') && ~isempty(ops.region_list); region_list = ops.region_list; end
ops.region_list = f_sg_merge_entries([], region_list, t.keys.region, t.region);
region_params = [];
if isfield(ops, 'region_params'); region_params = ops.region_params; end
ops.region_params = f_sg_merge_entries([], region_params, t.keys.region_params, t.region_params);
app.SLM_ops = ops;

%% SLM in use (SLM_params_use, dropdown, region list view)
f_sg_select_slm(app, app.SLM_ops.SLM_type);

%%
f_sg_lut_load_list(app);

f_sg_set_lut(app);
f_sg_wfc_load_list(app);      % WFC dropdown (when it exists in the app)

%% objectives
objectives = app.SLM_ops.objectives;
app.ObjectiveDropDown.Items = unique({objectives.obj_name},'stable');
current_obj = objectives(strcmpi(app.ObjectiveDropDown.Value, {objectives.obj_name}));
app.FOVsizeumEditField.Value = current_obj.FOV_size;

%% region params store (every SLM)
f_sg_load_load_regobj_params(app);

%% copy patterns
f_sg_initialize_xyz_table(app);
f_sg_ops_snapshot(app);                                      % what the ops files define: the saved state only adds

%%
app.PWsmoothstdEditField.Value = app.SLM_ops.pw_calibration.smooth_std;
app.PWmincorrthreshEditField.Value = app.SLM_ops.pw_calibration.min_thresh;
app.PWsqrt2pCheckBox.Value = app.SLM_ops.pw_calibration.pw_sqrt;

%%
app.ZoomEditField.Value = app.SLM_ops.zoom;


end