function f_sg_state_load(app)
% Load the saved state (f_sg_state_save) on top of the ops files, adding only (12-29, master; as the Python GUI):
% regions, region params, the regions each SLM uses and pattern groups the ops files don't have. An entry named like
% an ops one is not loaded (the ops files win; listed). Older files (format 2: edited entries, the SLMs' LUT / WFC /
% regions_use) load the same way: their edits to ops entries and their LUT / WFC choices are skipped (said), regions
% they added are kept. Runs at startup (f_sg_gui_startup); no file: nothing (said).
fname = f_sg_saved_state_file(app.SLM_ops.GUI_dir);
if ~exist(fname, 'file')
    fprintf('Saved state: no %s yet (written when you add a group / region)\n', fname);
    return
end
if ~isfield(app.SLM_ops, 'ops_keys')
    error('Saved state: no ops snapshot (f_sg_ops_snapshot runs at startup): not loaded');
end
s = load(fname, 'saved_data');
s = s.saved_data;
k = app.SLM_ops.ops_keys;
t = f_sg_default_templates();
skipped = {};

%% regions (geometry) and region params: added unless the ops files have them
n_reg = 0; n_rp = 0;
if isfield(s, 'region_list') && ~isempty(s.region_list)
    for e = s.region_list(:)'
        if ismember(lower(e.reg_name), k.region)
            skipped{end + 1} = ['region ' e.reg_name]; %#ok<AGROW>
        else
            app.SLM_ops.region_list = f_sg_merge_entries(app.SLM_ops.region_list, e, t.keys.region, t.region);
            n_reg = n_reg + 1;
        end
    end
end
if isfield(s, 'region_obj_params') && ~isempty(s.region_obj_params)
    for e = s.region_obj_params(:)'
        key = strjoin({e.SLM_name, e.obj_name, e.reg_name}, '|');
        if ismember(lower(key), k.region_params)
            skipped{end + 1} = ['region params ' key]; %#ok<AGROW>
        else
            app.region_obj_params = f_sg_merge_entries(app.region_obj_params, e, t.keys.region_params, t.region_params);
            n_rp = n_rp + 1;
        end
    end
end

%% the regions each SLM uses: GUI-added ones appended (format 3: regions_added; format 2: from its SLM_params)
added = struct('SLM_name', {}, 'reg_names', {});
if isfield(s, 'regions_added')
    added = s.regions_added;
elseif isfield(s, 'SLM_params') && ~isempty(s.SLM_params)
    for e = s.SLM_params(:)'
        ru = e.regions_use;
        if ~isempty(ru)
            added(end + 1) = struct('SLM_name', e.SLM_name, 'reg_names', {ru(~ismember(lower(ru), k.region))}); %#ok<AGROW>
        end
    end
    fprintf('Saved state (older file): its LUT / WFC / regions-used choices are not loaded (the ops files win)\n');
end
store_names = lower({app.SLM_ops.region_list.reg_name});
n_ru = 0;
for e = added(:)'
    j = find(strcmpi({app.SLM_ops.SLM_params.SLM_name}, e.SLM_name), 1);
    if isempty(j) || isempty(app.SLM_ops.SLM_params(j).regions_use)
        continue                                             % unknown SLM, or it uses every region already
    end
    ru = app.SLM_ops.SLM_params(j).regions_use;
    new = e.reg_names(~ismember(lower(e.reg_names), lower(ru)) & ismember(lower(e.reg_names), store_names));
    app.SLM_ops.SLM_params(j).regions_use = [ru(:)', new(:)'];
    n_ru = n_ru + numel(new);
end
regions_changed = n_reg + n_rp + n_ru > 0;                  % else startup's calibrations already fit (no 2nd load)

%% pattern groups: added unless the ops files have one of that name
n_pat = 0;
if isfield(s, 'xyz_patterns') && ~isempty(s.xyz_patterns)
    for p = s.xyz_patterns(:)'
        if ismember(lower(p.pat_name), k.pattern)
            skipped{end + 1} = ['pattern group ' p.pat_name]; %#ok<AGROW>
            continue
        end
        if any(strcmpi(p.pat_name, {app.xyz_patterns.pat_name}))
            continue
        end
        p.xyz_pts = table_columns(app, p.xyz_pts);
        app.xyz_patterns = join_structs(app.xyz_patterns, p);
        n_pat = n_pat + 1;
    end
end
fprintf('Saved state loaded (GUI additions): %d region(s), %d region-params entr(ies), %d pattern group(s) from %s\n', ...
        n_reg, n_rp, n_pat, fname);
if ~isempty(skipped)
    fprintf('Saved state: in the ops files, so not loaded (the ops files win; change f_SLM_local_ops.m to change them): %s\n', ...
            strjoin(skipped, ', '));
end

%% the SLM in use (its regions_use may have grown), region view, calibrations, dropdowns
app.SLM_ops.SLM_params_use = app.SLM_ops.SLM_params(strcmpi({app.SLM_ops.SLM_params.SLM_name}, app.SLM_ops.SLM_type));
f_sg_load_region_list(app);
if regions_changed
    f_sg_load_calibration(app)
end
reg_names = {app.region_list.reg_name};
app.SelectRegionDropDown.Items = reg_names;
app.CurrentregionDropDown.Items = reg_names;
dd = struct();
if isfield(s, 'dd'); dd = s.dd; end
if isfield(dd, 'SelectRegionDropDown') && any(strcmpi(dd.SelectRegionDropDown, reg_names))
    app.SelectRegionDropDown.Value = dd.SelectRegionDropDown;
end
app.PatterngroupDropDown.Items = {app.xyz_patterns.pat_name};
app.PatternDropDownCtr.Items = [{'None'}, app.xyz_patterns.pat_name];
app.PatternDropDownAI.Items = [{'None'}, app.xyz_patterns.pat_name];
pat_idx = 1;
if isfield(dd, 'PatterngroupDropDown')
    j = find(strcmpi(dd.PatterngroupDropDown, {app.xyz_patterns.pat_name}), 1);
    if ~isempty(j); pat_idx = j; end
end
f_sg_reg_update(app);
f_sg_pat_update(app, pat_idx);       % sets Current region; skips groups for regions this SLM doesn't use
if regions_changed
    f_sg_update_all_corrections(app);                       % the added params' derived data (LUT, affine, AO, PW)
end
end

function tab = table_columns(app, tab_load)
% a saved group's table with the current columns (missing ones at their defaults)
tab = f_sg_initialize_tabxyz(app, numel(tab_load.X));
for n = 1:numel(app.GUI_ops.table_var_names)
    name = app.GUI_ops.table_var_names{n};
    if any(strcmpi(tab_load.Properties.VariableNames, name))
        tab.(name) = tab_load.(name);
    end
end
end

function a = join_structs(a, b)
% struct arrays only concatenate with the same fields: each gets the other's missing ones, empty
for f = setdiff(fieldnames(b), fieldnames(a))'
    [a.(f{1})] = deal([]);
end
for f = setdiff(fieldnames(a), fieldnames(b))'
    b.(f{1}) = [];
end
a = [a, orderfields(b, a)];
end
