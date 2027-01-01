function f_sg_wfc_update(app)
% WFC dropdown changed: set SLM_params_use.WFC_fname (+ WFC_wavelength from "at<nm>" in the name), load it
% (f_sg_load_wfc, fails loud: then the dropdown goes back), re-upload the current pattern (the blank stays all 0).
% Every pattern built afterwards includes it (f_sg_get_reg_deets -> f_sg_lut_apply_reg_corr)

name = app.WFCDropDown.Value;
ops = app.SLM_ops;
p = ops.SLM_params_use;
old_name = ''; if isfield(p, 'WFC_fname'); old_name = p.WFC_fname; end

if strcmp(name, 'None')
    p.WFC_fname = '';
else
    p.WFC_fname = name;
    tok = regexp(name, 'at(\d{3,4})', 'tokens', 'once');      % e.g. slm6714_at1064_75C_WFC.bmp
    if ~isempty(tok)
        p.WFC_wavelength = str2double(tok{1});
    end
end
ops.SLM_params_use = p;
try
    [wfc, wfc_wavelength] = f_sg_load_wfc(ops);
catch err
    fprintf(2, 'WFC not changed: %s\n', err.message);
    if isempty(old_name); app.WFCDropDown.Value = 'None'; else; app.WFCDropDown.Value = old_name; end
    return
end
f_sg_set_slm_field(app, 'WFC_fname', p.WFC_fname);           % store too: kept on SLM switch (not saved: the ops files win)
f_sg_set_slm_field(app, 'WFC_wavelength', p.WFC_wavelength);
app.SLM_ops.WFC_full = wfc;
app.SLM_ops.WFC_wavelength = wfc_wavelength;
app.SLM_blank_pointer.Value = reshape(f_sg_blank_lut(app)', [], 1);
if isempty(wfc); disp('WFC: none'); end

% current pattern again, now with this WFC (as the AO / LUT correction buttons)
if isfield(app.GUI_buffer, 'current_SLM_coord') && ~isempty(app.GUI_buffer.current_SLM_coord)
    f_sg_xyz_upload_coord(app, app.GUI_buffer.current_SLM_coord);
end

end
