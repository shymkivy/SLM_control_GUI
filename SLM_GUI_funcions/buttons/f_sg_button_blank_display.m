function f_sg_button_blank_display(app)

app.SLM_phase = app.SLM_blank_phase;
app.SLM_phase_corr = app.SLM_blank_phase;
app.SLM_phase_corr_lut = f_sg_blank_lut(app);       % 0, or the WFC if the SLM has one
app.current_SLM_coord = f_sg_get_coords(app, 'zero');

app.SLM_phase_plot.CData = app.SLM_phase_corr+pi;
app.SLM_gh_phase_preview = app.SLM_phase_corr;

f_sg_upload_image_to_SLM(app);   
disp('SLM blank uploaded');

end