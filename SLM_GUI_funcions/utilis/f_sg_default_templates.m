function t = f_sg_default_templates()
% Layer 1 of the config (built-in defaults): one template per type, and the key fields of each.
% f_SLM_default_ops (layer 2), the saved GUI state (layer 3) and live edits (layer 4) are merged on top by
% key (f_sg_merge_entries); a field missing from an entry comes from here. Fields that depend on the
% SLM/region (phase diameter of new region params) are computed by f_sg_new_reg_params.
% Plan: little_shits_place\MATLAB_CONFIG_LAYERS_PLAN.md

t.SLM = struct('SLM_name', '', 'is_OD', 0, 'SDK_ver', '', 'bit_depth', 8, 'height', [], 'width', [], ...
    'lut_fname', '', 'init_lut_fname', '', 'WFC_fname', '', 'WFC_wavelength', [], 'SLM_SDK_dir', '', ...
    'regions_use', {{}});                       % regions_use {} = every region
t.objective = struct('obj_name', '', 'FOV_size', [], 'magnification', [], 'orbital', 1);
t.region = struct('reg_name', '', 'height_range', [0, 1], 'width_range', [0, 1]);

rp.obj_name = '';
rp.SLM_name = '';
rp.reg_name = '';
rp.phase_diameter = [];                         % new entries: region height in px, f_sg_new_reg_params
rp.zero_outside_phase_diameter = true;
rp.beam_diameter = [];
rp.wavelength = 940;
rp.effective_NA = .5;
rp.lut_correction_fname = [];
rp.xyz_affine_tf_fname = [];
rp.AO_correction_fname = [];
rp.point_weight_correction_fname = [];
rp.lut_correction_data = [];                    % derived (loaded from the files, never saved)
rp.xyz_affine_tf_mat = [];
rp.AO_wf = [];
rp.pw_corr_data = [];
rp.xyz_offset = [0 0 0];
rp.xy_over_z_offset = [0 0];                    % axial beam offset by z
rp.zero_order_supp_phase = 0;                   % radians
rp.zero_order_supp_w = 0;
rp.beam_dump_xy = [0 0];
t.region_params = rp;

t.keys.SLM = {'SLM_name'};
t.keys.objective = {'obj_name'};
t.keys.region = {'reg_name'};
t.keys.region_params = {'SLM_name', 'obj_name', 'reg_name'};

end
