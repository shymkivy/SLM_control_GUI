function f_sg_init_slm_buffers(app)
% everything sized by the SLM (app.SLM_ops.sdkObj height/width): at startup (f_sg_initialize_GUI_params)
% and when the SLM type changes (f_sg_params_SLM_type)

SLMm = app.SLM_ops.sdkObj.height;
SLMn = app.SLM_ops.sdkObj.width;

app.SLMheightEditField.Value = SLMm;
app.SLMwidthEditField.Value = SLMn;

% Gen tab Fresnel lens / Zernike: centre = offset (px) from the centre of the region it is generated on,
% radius 0 = auto from the region (f_sg_gh_gen_image), so the defaults fit every region and SLM
app.FresCenterXEditField.Value = 0;
app.FresCenterYEditField.Value = 0;
app.FresRadiusEditField.Value = 0;
app.CenterXEditField.Value = 0;
app.CenterYEditField.Value = 0;
app.RadiusEditField.Value = 0;
tip_c = 'Offset (px) of the pattern centre from the centre of the current region; 0 = region centre';
app.FresCenterXEditField.Tooltip = tip_c; app.FresCenterYEditField.Tooltip = tip_c;
app.CenterXEditField.Tooltip = tip_c; app.CenterYEditField.Tooltip = tip_c;
app.FresRadiusEditField.Tooltip = 'Lens radius (px); 0 = half the region height';
app.RadiusEditField.Tooltip = 'Zernike pupil radius (px); 0 = half the smaller side of the region';

% blank image
app.SLM_blank_phase = zeros(SLMm, SLMn);
app.SLM_blank_pointer = f_sg_initialize_pointer(app);
app.SLM_blank_pointer.Value = reshape(f_sg_blank_lut(app)', [], 1);     % 0, or the WFC if the SLM has one

app.SLM_phase = app.SLM_blank_phase;
app.SLM_phase_corr = app.SLM_blank_phase;
app.SLM_phase_corr_lut = zeros(SLMm, SLMn, 'uint8');

app.SLM_image_pointer = f_sg_initialize_pointer(app);
app.SLM_image_pointer.Value = f_sg_im_to_pointer(app.SLM_blank_phase);

% gh stuff
app.SLM_gh_phase_preview = app.SLM_blank_phase;
app.SLM_phase_plot = imagesc(app.UIAxesGenerateHologram, app.SLM_blank_phase+pi);
axis(app.UIAxesGenerateHologram, 'tight');
axis(app.UIAxesGenerateHologram, 'equal');
app.UIAxesGenerateHologram.CLim = [0 2*pi];

app.current_SLM_coord = f_sg_get_coords(app, 'zero');

end
