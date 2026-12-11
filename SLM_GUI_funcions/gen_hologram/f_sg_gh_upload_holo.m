function f_sg_gh_upload_holo(app)
% Upload Hologram (12-09): builds the selected sub-tab's pattern first (f_sg_gh_preview: the fields and region as
% they are now; was the last Generate, maybe for another region / tab), then uploads the current region's part

if ~f_sg_gh_preview(app)
    return;
end

reg1 = f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value);

% only the current region, as on the SLM (the lut line below) and as XYZ upload: the other region keeps its pattern
app.SLM_phase(reg1.m_idx, reg1.n_idx) = app.SLM_gh_phase_preview(reg1.m_idx, reg1.n_idx);
app.SLM_phase_corr(reg1.m_idx, reg1.n_idx) = app.SLM_gh_phase_preview(reg1.m_idx, reg1.n_idx);

app.SLM_phase_corr_lut(reg1.m_idx, reg1.n_idx) = f_sg_lut_apply_reg_corr(app.SLM_phase_corr(reg1.m_idx, reg1.n_idx), reg1);

f_sg_upload_image_to_SLM(app);

end