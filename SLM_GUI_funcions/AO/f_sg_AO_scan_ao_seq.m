function [frames2, num_scans_done] = f_sg_AO_scan_ao_seq(app, input_AO_phase, zernike_scan_sequence, num_scans_done, ao_temp)

reg1 = ao_temp.reg1;
init_SLM_phase_corr_lut = ao_temp.init_SLM_phase_corr_lut;
holo_phase = ao_temp.current_holo_phase;

num_scans = numel(zernike_scan_sequence);

holo_frames = cell(num_scans, 1);
for n_scan = 1:num_scans
    % add zernike pol on top of image
    full_corr = zernike_scan_sequence{n_scan};
    ao_corr = f_sg_AO_corr_to_phase(full_corr, ao_temp);

    % convert to exp and slm phase 
    complex_exp_corr = exp(1i*(holo_phase + input_AO_phase + ao_corr));
    SLM_phase_corr = angle(complex_exp_corr);
    
    SLM_phase_corr(~reg1.pupil_mask) = 0;       % AO frame: defocus / Zernikes, 0 outside the pupil always (12-01)
    
    % apply lut
    init_SLM_phase_corr_lut(reg1.m_idx, reg1.n_idx) = f_sg_lut_apply_reg_corr(SLM_phase_corr, reg1);
    holo_frames{n_scan} = init_SLM_phase_corr_lut;
end

% upload + scan per the Scan type (f_sg_AO_acquire_frames)
[frames, num_scans_done] = f_sg_AO_acquire_frames(app, ao_temp, holo_frames, num_scans_done);
frames2 = f_sg_AO_crop_window(frames, ao_temp.im_m_idx, ao_temp.im_n_idx);     % bead near the edge: padded

end