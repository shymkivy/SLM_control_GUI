function f_sg_wfc_load_list(app)
% WFC dropdown (next to LUT): 'None' + the files in the LUT folder with "WFC" in the name (any case);
% value = SLM_params_use.WFC_fname. No-op until the WFCDropDown exists in the app (App Designer)

if ~isprop(app, 'WFCDropDown')
    return
end
f = dir(fullfile(app.SLM_ops.lut_dir, '*WFC*'));
f = f(~[f.isdir]);
items = [{'None'}, {f.name}];
p = app.SLM_ops.SLM_params_use;
val = 'None';
if isfield(p, 'WFC_fname') && ~isempty(p.WFC_fname)
    if ~any(strcmp(p.WFC_fname, items))
        error('WFC file %s (SLM_params WFC_fname) is not in %s', p.WFC_fname, app.SLM_ops.lut_dir);
    end
    val = p.WFC_fname;
end
app.WFCDropDown.Items = items;
app.WFCDropDown.Value = val;
app.WFCDropDown.Tooltip = ['Wavefront correction (SLM flatness) of this SLM: added in phase before the LUTs, ' ...
    'scaled to each region''s wavelength, in every pattern built after the change. File name "...at<nm>..." gives the ' ...
    'wavelength it was measured at (else SLM_params WFC_wavelength). Must match the SLM size.'];

end
