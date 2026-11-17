function f_sg_ops_load(app)
% Load ops: regions, region params and pattern groups saved by f_sg_ops_save. Regions are filtered
% to the ones the current SLM uses (regions_use), as at startup / SLM switch

fname = [app.SLM_ops.GUI_dir '\SLM_GUI_local_ops.mat'];      % where f_sg_ops_save writes

if ~exist(fname, 'file')
    fprintf('Load ops: no %s (Save ops writes it)\n', fname);
    return
end

load_data = load(fname, 'saved_data');
load_data = load_data.saved_data;

%%
temp_region_list = repmat(app.SLM_ops.default_region_list, [1, numel(load_data.region_list)]);
for n_reg = 1:numel(load_data.region_list)
    temp_region_list(n_reg) = f_copy_fields(app.SLM_ops.default_region_list, load_data.region_list(n_reg));
end
temp_region_list = f_sg_regions_for_slm(app, temp_region_list);
if isempty(temp_region_list)
    fprintf('Load ops: none of the saved regions (%s) is used on %s; nothing loaded\n', ...
        strjoin({load_data.region_list.reg_name}, ', '), app.SLMtypeDropDown.Value);
    return
end
app.region_list = temp_region_list;

%%
def_region_params.obj_name = app.SLM_ops.default_objectives.obj_name;
def_region_params.SLM_name = app.SLM_ops.SLM_params(1).SLM_name;
def_region_params.reg_name = 'Full SLM';
def_region_params = f_copy_fields(def_region_params, app.SLM_ops.default_region_params);
temp_region_obj_params = repmat(def_region_params, [1, numel(load_data.region_obj_params)]);
for n_reg = 1:numel(load_data.region_obj_params)
    temp1 = f_copy_fields(app.SLM_ops.default_region_params, load_data.region_obj_params(n_reg));
    temp_region_obj_params(n_reg) = temp1;
end
app.region_obj_params = temp_region_obj_params;

%%
temp_xyz = load_data.xyz_patterns;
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
sel_reg = load_data.dd.SelectRegionDropDown;
if ~any(strcmpi(sel_reg, reg_names))
    fprintf('Load ops: saved region ''%s'' not used on %s, selected ''%s''\n', sel_reg, app.SLMtypeDropDown.Value, reg_names{1});
    sel_reg = reg_names{1};
end
app.SelectRegionDropDown.Value = sel_reg;

app.PatterngroupDropDown.Items = {app.xyz_patterns.pat_name};
app.PatternDropDownCtr.Items = [{'None'}, app.xyz_patterns.pat_name];
app.PatternDropDownAI.Items = [{'None'}, app.xyz_patterns.pat_name];
pat_idx = find(strcmpi(load_data.dd.PatterngroupDropDown, {app.xyz_patterns.pat_name}), 1);
if isempty(pat_idx)
    fprintf('Load ops: saved pattern group ''%s'' not in the file, selected ''%s''\n', load_data.dd.PatterngroupDropDown, app.xyz_patterns(1).pat_name);
    pat_idx = 1;
end

f_sg_reg_update(app);
f_sg_pat_update(app, pat_idx);       % sets Current region; skips groups for regions this SLM doesn't use

f_sg_update_all_corrections(app);

end
