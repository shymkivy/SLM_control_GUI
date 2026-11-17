function f_sg_init_slm_buffers(app)
% everything sized by the SLM (app.SLM_ops.sdkObj height/width): at startup (f_sg_initialize_GUI_params)
% and when the SLM type changes (f_sg_params_SLM_type)

SLMm = app.SLM_ops.sdkObj.height;
SLMn = app.SLM_ops.sdkObj.width;

app.SLMheightEditField.Value = SLMm;
app.SLMwidthEditField.Value = SLMn;

% Fresnel lens
app.FresCenterXEditField.Value = SLMn/2;
app.FresCenterYEditField.Value = SLMm/2;
app.FresRadiusEditField.Value = SLMm/2;

% zernike
app.CenterXEditField.Value = floor(SLMn/2);
app.CenterYEditField.Value = floor(SLMm/2);
app.RadiusEditField.Value = min([SLMm, SLMm])/2;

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
