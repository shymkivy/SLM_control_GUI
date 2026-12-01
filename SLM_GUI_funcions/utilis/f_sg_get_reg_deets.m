function region_obj_params = f_sg_get_reg_deets(app, name_tag)

if ~exist('name_tag', 'var')
    name_tag = app.CurrentregionDropDown.Value;
end
if isempty(name_tag)
    name_tag = app.CurrentregionDropDown.Value;
end

current_reg = app.region_list(strcmpi(name_tag, {app.region_list.reg_name}));

%app.SLMtypeDropDown.Value
reg_params_idx = f_sg_get_reg_params_idx(app, name_tag);
region_obj_params = app.region_obj_params(reg_params_idx);
% no default fallback: uncalibrated params (no LUT correction / affine / AO) would upload silently
if isempty(region_obj_params)
    error('No region parameters for region ''%s'', objective ''%s'', SLM ''%s''. Set them in the region editor and press Save region.', ...
        name_tag, app.ObjectiveDropDown.Value, app.SLMtypeDropDown.Value);
elseif numel(region_obj_params) > 1
    error('%d region parameter sets for region ''%s'', objective ''%s'', SLM ''%s'' (expected one)', ...
        numel(region_obj_params), name_tag, app.ObjectiveDropDown.Value, app.SLMtypeDropDown.Value);
end

% load objective params
objectives = app.SLM_ops.objectives(strcmpi(region_obj_params.obj_name, {app.SLM_ops.objectives.obj_name}));
region_obj_params = f_copy_fields(region_obj_params, objectives);

% get slm region
m = current_reg.height_range;
n = current_reg.width_range;

fSLMm = app.SLM_ops.sdkObj.height;
fSLMn = app.SLM_ops.sdkObj.width;

m_px = (1:fSLMm)'/fSLMm;
n_px = (1:fSLMn)'/fSLMn;

m_idx = logical((m_px>m(1)).*(m_px<=m(2)));
n_idx = logical((n_px>n(1)).*(n_px<=n(2)));

SLMm = sum(m_idx);
SLMn = sum(n_idx);


xlm = linspace(-SLMm/region_obj_params.phase_diameter, SLMm/region_obj_params.phase_diameter, SLMm);
xln = linspace(-SLMn/region_obj_params.phase_diameter, SLMn/region_obj_params.phase_diameter, SLMn);
[fX, fY] = meshgrid(xln, xlm);
[~, RHO] = cart2pol(fX, fY);
holo_mask = true(SLMm, SLMn);

if region_obj_params.zero_outside_phase_diameter     % this region's saved flag (editor checkbox -> Save region), not the editor
    holo_mask(RHO>1) = 0;
end

if ~app.ApplyXYZcalibrationButton.Value  
    region_obj_params.xyz_offset = [0 0 0];
end

region_obj_params.SLMm = SLMm;
region_obj_params.SLMn = SLMn;
region_obj_params.m_idx = m_idx;
region_obj_params.n_idx = n_idx;
region_obj_params.holo_mask = holo_mask;
region_obj_params.pupil_mask = RHO <= 1;       % the pupil circle always (defocus / Zernike parts are 0 outside it, f_sg_zero_outside_pupil)

% WFC of this region in radians at the region's wavelength (same optical path, phase ~ 1/wavelength);
% added before the LUTs in f_sg_lut_apply_reg_corr
region_obj_params.WFC_phase = [];
if isfield(app.SLM_ops, 'WFC_full') && ~isempty(app.SLM_ops.WFC_full)
    region_obj_params.WFC_phase = double(app.SLM_ops.WFC_full(m_idx, n_idx))/256*2*pi ...
        * app.SLM_ops.WFC_wavelength / region_obj_params.wavelength;
end
region_obj_params.objective_RI = app.ObjectiveRIEditField.Value;
region_obj_params.tube_length = app.TubelengthEditField.Value;

end