function reg_params = f_sg_strip_region_params(reg_params)
% region params for saving: derived data emptied (the fields stay, so loaders see the same struct)
% lut_correction_data, xyz_affine_tf_mat, AO_wf, pw_corr_data are rebuilt from the *_fname fields
% (f_sg_update_all_corrections); holo_mask, m_idx, n_idx from the region (f_sg_get_reg_deets)
% AO_wf alone holds all_modes (~250 MB) and cfit objects

derived = {'lut_correction_data', 'xyz_affine_tf_mat', 'AO_wf', 'pw_corr_data', 'holo_mask', 'pupil_mask', 'm_idx', 'n_idx', 'WFC_phase'};
for n_reg = 1:numel(reg_params)
    for n_f = 1:numel(derived)
        if isfield(reg_params, derived{n_f})
            reg_params(n_reg).(derived{n_f}) = [];
        end
    end
end

end
