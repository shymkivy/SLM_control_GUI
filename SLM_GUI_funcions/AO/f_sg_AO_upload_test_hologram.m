function f_sg_AO_upload_test_hologram(app)
% AO tab "Upload hologram": the Zernike test pattern on the current region with its WFC + regional LUT
% correction (f_sg_lut_apply_reg_corr), as every other upload; the rest of the SLM blank (as before)
reg1 = f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value);
phase = f_sg_AO_gen_test_hologram(app);             % 0..2pi on the region, SLM_blank_phase elsewhere
img = uint8(phase/(2*pi)*256);                       % as f_sg_im_to_pointer
img(reg1.m_idx, reg1.n_idx) = f_sg_lut_apply_reg_corr(phase(reg1.m_idx, reg1.n_idx) - pi, reg1);
app.SLM_image_pointer.Value = reshape(img', [], 1);
f_SLM_update(app.SLM_ops, app.SLM_image_pointer);
end
