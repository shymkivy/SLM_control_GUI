function f_sg_state_save(app)
% The saved state (<GUI dir>\SLM_GUI_saved_state.mat): only what the GUI added on top of the ops files
% (f_SLM_default_ops + f_SLM_local_ops), which it never changes (12-29, master; as the Python GUI's saved state):
% regions added in the region editor (geometry, while an SLM uses them) and the SLMs that use them, region params for
% SLM / objective / region combinations the ops files don't have, pattern groups not in the ops files, and the
% dropdown choices. Edits to ops entries (and LUT / WFC choices) are not kept. Written automatically after Add /
% Save / Delete group, the pattern editor's Save groups, Add / Save / Delete region, and on close
% (f_sg_state_autosave); loaded at startup (f_sg_state_load). Format 3.
if ~isfield(app.SLM_ops, 'ops_keys')
    error('Saved state: no ops snapshot (f_sg_ops_snapshot runs at startup): nothing saved');
end
ops = app.SLM_ops;
k = ops.ops_keys;

% regions each SLM uses (empty regions_use = every region of the store)
all_names = {ops.region_list.reg_name};
used = {};
added = struct('SLM_name', {}, 'reg_names', {});
for s = 1:numel(ops.SLM_params)
    ru = ops.SLM_params(s).regions_use;
    if isempty(ru)
        ru = all_names;
    end
    used = [used, ru(:)']; %#ok<AGROW>
    j = find(strcmpi({k.slm.SLM_name}, ops.SLM_params(s).SLM_name), 1);
    ops_ru = {};
    if ~isempty(j); ops_ru = k.slm(j).regions_use; end
    if isempty(ops_ru); ops_ru = k.region; end               % the ops files: every ops region
    new_ru = ru(~ismember(lower(ru), lower(ops_ru)));
    if ~isempty(ops.SLM_params(s).regions_use) && ~isempty(new_ru)
        added(end + 1) = struct('SLM_name', ops.SLM_params(s).SLM_name, 'reg_names', {new_ru(:)'}); %#ok<AGROW>
    end
end
gui_region = ~ismember(lower(all_names), k.region);
keep_region = gui_region & ismember(lower(all_names), lower(used));      % a deleted GUI region: dropped
saved_data.format = 3;
saved_data.region_list = ops.region_list(keep_region);
saved_data.regions_added = added;
rp_keys = lower(arrayfun(@(e) strjoin({e.SLM_name, e.obj_name, e.reg_name}, '|'), app.region_obj_params, ...
    'UniformOutput', false));
rp_reg = lower({app.region_obj_params.reg_name});
rp_keep = ~ismember(rp_keys, k.region_params) & (ismember(rp_reg, k.region) | ...
    ismember(rp_reg, lower(all_names(keep_region))));
saved_data.region_obj_params = f_sg_strip_region_params(app.region_obj_params(rp_keep));   % derived data rebuilt on load
saved_data.xyz_patterns = app.xyz_patterns(~ismember(lower({app.xyz_patterns.pat_name}), k.pattern));
saved_data.dd.SelectRegionDropDown = app.SelectRegionDropDown.Value;
saved_data.dd.PatterngroupDropDown = app.PatterngroupDropDown.Value;
saved_data.dd.CurrentregionDropDown = app.CurrentregionDropDown.Value;

fname = f_sg_saved_state_file(ops.GUI_dir);
save(fname, 'saved_data');
fprintf('Saved state written (GUI additions): %d region(s), %d region-params entr(ies), %d pattern group(s) to %s\n', ...
    numel(saved_data.region_list), numel(saved_data.region_obj_params), numel(saved_data.xyz_patterns), fname);
end
