function f_sg_state_load(app)
% Load state = layer 3 of the config (MATLAB_CONFIG_LAYERS_PLAN.md): the saved GUI changes are merged into
% the store by key (every SLM; entries not in the file are kept), then the SLM in use is refreshed.
% Older files (no format field: one SLM's regions + params, a full snapshot) merge the same way.
% Pattern groups and dropdowns as before.

fname = f_sg_saved_state_file(app.SLM_ops.GUI_dir);      % where f_sg_state_save writes; an old SLM_GUI_local_ops.mat is copied to it once

if ~exist(fname, 'file')
    fprintf('Load state: no %s (Save state writes it)\n', fname);
    return
end

load_data = load(fname, 'saved_data');
load_data = load_data.saved_data;
t = f_sg_default_templates();

%% merge into the store; loaded entries count as GUI changes (saved again by the next Save state)
n_slm = 0; n_reg = 0; n_rp = 0;      % parts missing from the file are skipped (no direct field reads below)
if isfield(load_data, 'SLM_params') && ~isempty(load_data.SLM_params)
    app.SLM_ops.SLM_params = f_sg_merge_entries(app.SLM_ops.SLM_params, load_data.SLM_params, t.keys.SLM, t.SLM);
    for k = 1:numel(load_data.SLM_params); f_sg_mark_edited(app, 'SLM', load_data.SLM_params(k).SLM_name); end
    n_slm = numel(load_data.SLM_params);
end
if isfield(load_data, 'region_list') && ~isempty(load_data.region_list)
    app.SLM_ops.region_list = f_sg_merge_entries(app.SLM_ops.region_list, load_data.region_list, t.keys.region, t.region);
    for k = 1:numel(load_data.region_list); f_sg_mark_edited(app, 'region', load_data.region_list(k).reg_name); end
    n_reg = numel(load_data.region_list);
end
if isfield(load_data, 'region_obj_params') && ~isempty(load_data.region_obj_params)
    lp = load_data.region_obj_params;
    app.region_obj_params = f_sg_merge_entries(app.region_obj_params, lp, t.keys.region_params, t.region_params);
    for k = 1:numel(lp); f_sg_mark_edited(app, 'region_params', {lp(k).SLM_name, lp(k).obj_name, lp(k).reg_name}); end
    n_rp = numel(lp);
end
fprintf('Load state: merged %d SLM, %d region, %d region-params entries from %s\n', n_slm, n_reg, n_rp, fname);

%% SLM in use: its (maybe changed) store entry, region view; a changed LUT is loaded as the LUT dropdown does
cur = app.SLM_ops.SLM_params(strcmpi({app.SLM_ops.SLM_params.SLM_name}, app.SLM_ops.SLM_type));
lut_changed = ~strcmpi(cur.lut_fname, app.SLM_ops.SLM_params_use.lut_fname);
app.SLM_ops.SLM_params_use = cur;
f_sg_load_region_list(app);
if lut_changed
    f_sg_lut_load_list(app);
    f_sg_set_lut(app);
    f_sg_lut_update_list(app);
end

%%
if isfield(load_data, 'xyz_patterns') && ~isempty(load_data.xyz_patterns)
    temp_xyz = load_data.xyz_patterns;
else
    disp('Load state: file has no pattern groups, kept the current ones');
    temp_xyz = app.xyz_patterns;
end
for n_pat = 1:numel(temp_xyz)
    tab_load = temp_xyz(n_pat).xyz_pts;
    num_rows = numel(tab_load.X);
    table_data = f_sg_initialize_tabxyz(app, num_rows);
    for n_varn = 1:numel(app.GUI_ops.table_var_names)
        temp_name = app.GUI_ops.table_var_names{n_varn};
        if sum(strcmpi(tab_load.Properties.VariableNames,temp_name))
            table_data.(temp_name) = tab_load.(temp_name);
        end
    end
    temp_xyz(n_pat).xyz_pts = table_data;
end
app.xyz_patterns = temp_xyz;

%%
f_sg_load_calibration(app)

% lists first: a dropdown Value must be one of its Items
reg_names = {app.region_list.reg_name};
app.SelectRegionDropDown.Items = reg_names;
app.CurrentregionDropDown.Items = reg_names;
dd = struct();
if isfield(load_data, 'dd'); dd = load_data.dd; end
if isfield(dd, 'SelectRegionDropDown')
    sel_reg = dd.SelectRegionDropDown;
else
    sel_reg = app.SelectRegionDropDown.Value;
    disp('Load state: file has no saved region selection, kept the current one');
end
if ~any(strcmpi(sel_reg, reg_names))
    fprintf('Load state: saved region ''%s'' not used on %s, selected ''%s''\n', sel_reg, app.SLMtypeDropDown.Value, reg_names{1});
    sel_reg = reg_names{1};
end
app.SelectRegionDropDown.Value = sel_reg;

app.PatterngroupDropDown.Items = {app.xyz_patterns.pat_name};
app.PatternDropDownCtr.Items = [{'None'}, app.xyz_patterns.pat_name];
app.PatternDropDownAI.Items = [{'None'}, app.xyz_patterns.pat_name];
if isfield(dd, 'PatterngroupDropDown')
    sel_pat = dd.PatterngroupDropDown;
else
    sel_pat = app.PatterngroupDropDown.Value;
    disp('Load state: file has no saved pattern group selection, kept the current one');
end
pat_idx = find(strcmpi(sel_pat, {app.xyz_patterns.pat_name}), 1);
if isempty(pat_idx)
    fprintf('Load state: saved pattern group ''%s'' not in the file, selected ''%s''\n', sel_pat, app.xyz_patterns(1).pat_name);
    pat_idx = 1;
end

f_sg_reg_update(app);
f_sg_pat_update(app, pat_idx);       % sets Current region; skips groups for regions this SLM doesn't use

f_sg_update_all_corrections(app);

end
