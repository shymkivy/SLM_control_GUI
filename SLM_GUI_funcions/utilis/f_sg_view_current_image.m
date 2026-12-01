function f_sg_view_current_image(app)
% Predicted image of what is on the SLM, through the sample: the sample aberration is taken as minus the
% region's AO correction at the viewed depth (zeros without an AO file). Uploaded with AO -> clean points;
% uploaded without AO -> the aberrated image (11-30: was SLM_phase (no AO) minus AO only with Apply AO on)

coord = app.current_SLM_coord;

if ~isempty(coord)
    reg1 = f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value);

    %% generate holo (need to apply AO separately for each)
    view_z = app.fftdefocusumEditField.Value;

    % sample aberration: from the AO file whether or not the upload used it (zeros if none loaded)
    AO_phase = f_sg_AO_get_z_corrections(app, reg1, view_z);
    has_ao = any(AO_phase(:));

    % load and prepare current phase: what was uploaded (incl. AO if Apply AO was on)
    SLM_phase_full = app.SLM_phase_corr;
    SLM_phase = SLM_phase_full(reg1.m_idx, reg1.n_idx);

    [im_amp, x_lab, y_lab] = f_sg_compute_holo_fft(reg1, SLM_phase, view_z, AO_phase, app.UsegaussianbeamampCheckBox.Value);

    title_tag = '';
    if has_ao
        title_tag = '; sample aberration = -AO';
    end
    if app.fftampsquaredCheckBox.Value
        im_amp = im_amp.^2;
        title_tag = sprintf('%s; squared (2P)', title_tag);
    end

    f_sg_view_hologram_fft(app, im_amp, x_lab, y_lab);
    title(sprintf('Predicted image from current pattern at %.1f um%s;\n %s algorithm', view_z, title_tag, app.XYZpatalgotithmDropDown.Value), 'interpreter', 'none');

end


end
