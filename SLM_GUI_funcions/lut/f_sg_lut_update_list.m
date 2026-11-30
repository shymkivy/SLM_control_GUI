function f_sg_lut_update_list(app)
% LUT dropdown: load the LUT on the SLM and use its regional corrections

% update global and list
f_sg_lut_load_list(app);
app.SLM_ops.lut_fname = app.LUTDropDown.Value;
f_sg_set_slm_field(app, 'lut_fname', app.LUTDropDown.Value);   % what Activate (SDK object) and the correction list read; store too
if app.SLM_ops.SLM_params_use.is_OD
    f_sg_set_slm_field(app, 'init_lut_fname', app.LUTDropDown.Value);   % OverDrive: the dropdown is the regional init LUT
end
app.SLM_ops.lut_missing = 0;                % a LUT was picked: Activate allowed (f_sg_set_lut)
app.LUTDropDown.BackgroundColor = [0.96 0.96 0.96];

% load it on the SLM if active (global LUT, or OverDrive init LUT)
f_SLM_update_lut(app.SLM_ops);

f_sg_lut_correctios_load_list(app);

% first check if files exist
for n_reg = find(f_sg_cur_params_mask(app))      % SLM in use only (store holds every SLM)
    temp_fname = app.region_obj_params(n_reg).lut_correction_fname;
    temp_list = app.lut_corrections_list(:,1);
    if ~isempty(temp_fname)
        if ~sum(strcmpi(temp_fname, temp_list))
            % kept: belongs to another LUT, used again when that LUT is selected
            fprintf('Region ''%s'' (%s, %s): LUT correction ''%s'' is not in the %s corrections: none for this LUT\n', ...
                app.region_obj_params(n_reg).reg_name, app.region_obj_params(n_reg).SLM_name, app.region_obj_params(n_reg).obj_name, ...
                temp_fname, app.LUTDropDown.Value);
        end
    end
end

for n_reg = find(f_sg_cur_params_mask(app))      % SLM in use only (store holds every SLM)
    app.region_obj_params(n_reg).lut_correction_data = f_sg_get_corr_data(app, app.region_obj_params(n_reg).lut_correction_fname);
end

f_sg_reg_update(app);

end