function [frames_out, num_scans_done] = f_sg_AO_scan_z_defocus(app, z_range, num_scans_done, ao_temp)

reg1 = ao_temp.reg1;
init_SLM_phase_corr_lut = ao_temp.init_SLM_phase_corr_lut;
center_coord = ao_temp.current_coord;
current_AO_phase = ao_temp.current_AO_phase;

num_scans = numel(z_range);

z_range2 = z_range + center_coord.xyzp(3);

holo_frames = cell(num_scans, 1);
for n_z = 1:num_scans
    temp_coord = center_coord;
    temp_coord.xyzp(3) = z_range2(n_z);
    temp_coord_corr = f_sg_coord_correct(reg1, temp_coord);
    
    temp_holo_phase = f_sg_PhaseHologram2(temp_coord_corr, reg1);
    
    % convert to exp and slm phase 
    complex_exp_corr = exp(1i*(temp_holo_phase+current_AO_phase));
    SLM_phase_corr = angle(complex_exp_corr);

    SLM_phase_corr(~reg1.pupil_mask) = 0;       % AO frame: defocus / Zernikes, 0 outside the pupil always (12-01)

    % apply lut
    init_SLM_phase_corr_lut(reg1.m_idx, reg1.n_idx) = f_sg_lut_apply_reg_corr(SLM_phase_corr, reg1);
    holo_frames{n_z} = init_SLM_phase_corr_lut;
end

% upload + scan per the Scan type (f_sg_AO_acquire_frames)
[frames, num_scans_done] = f_sg_AO_acquire_frames(app, ao_temp, holo_frames, num_scans_done);
frames_out = f_sg_AO_crop_window(frames, ao_temp.im_m_idx, ao_temp.im_n_idx);  % bead near the edge: padded

end