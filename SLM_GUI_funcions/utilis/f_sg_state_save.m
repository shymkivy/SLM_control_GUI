function f_sg_state_save(app)
% Save state = layer 3 of the config (MATLAB_CONFIG_LAYERS_PLAN.md): only what was changed in the GUI, for
% every SLM (region params, region geometries, the SLM settings the GUI changes: LUT, WFC, regions_use),
% + pattern groups and dropdowns. Paths and hardware settings stay in f_SLM_default_ops. Load state merges it.

ops = app.SLM_ops;
ed = struct('SLM', {{}}, 'region', {{}}, 'region_params', {{}});
if isfield(ops, 'gui_edited')
    for f = fieldnames(ed)'
        if isfield(ops.gui_edited, f{1}); ed.(f{1}) = ops.gui_edited.(f{1}); end
    end
end
slm_fields = {'SLM_name', 'lut_fname', 'init_lut_fname', 'WFC_fname', 'WFC_wavelength', 'regions_use'};

saved_data.format = 2;
slm = ops.SLM_params(ismember(lower({ops.SLM_params.SLM_name}), lower(ed.SLM)));
saved_data.SLM_params = rmfield(slm, setdiff(fieldnames(slm), slm_fields));
saved_data.region_list = ops.region_list(ismember(lower({ops.region_list.reg_name}), lower(ed.region)));
rp_keys = arrayfun(@(e) lower(strjoin({e.SLM_name, e.obj_name, e.reg_name}, '|')), app.region_obj_params, 'UniformOutput', false);
saved_data.region_obj_params = f_sg_strip_region_params(app.region_obj_params(ismember(rp_keys, lower(ed.region_params))));   % derived data rebuilt on load
saved_data.xyz_patterns = app.xyz_patterns;

saved_data.dd.SelectRegionDropDown = app.SelectRegionDropDown.Value;
saved_data.dd.PatterngroupDropDown = app.PatterngroupDropDown.Value;
saved_data.dd.CurrentregionDropDown = app.CurrentregionDropDown.Value;

fname = f_sg_saved_state_file(ops.GUI_dir);      % SLM_GUI_saved_state.mat (was SLM_GUI_local_ops.mat, 12-01)
save(fname, 'saved_data');
fprintf('Save state: changed in the GUI: %d SLM, %d region, %d region-params entries; %d pattern groups -> %s\n', ...
    numel(saved_data.SLM_params), numel(saved_data.region_list), numel(saved_data.region_obj_params), ...
    numel(saved_data.xyz_patterns), fname);

end
