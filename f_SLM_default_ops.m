function ops = f_SLM_default_ops(GUI_dir)

ops = struct;

%% Which SLM is default ???? 
ops.SLM_type = 'BNS1920'; % 'BNS1920', 'BNS512', 'BNS512OD', 'BNS512OD_sdk3'
% BNS1920
% BNS512OD with OverDrive (OD) in 901D
% BNS512 standard on prairie 1 or 901 not using OD

%% for meadowlark ImageGen and GS algorithm

ops.imageGen_ver = '4857';
ops.imageGen_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_1920_4_857';       % newer version

% ops.imageGen_ver = '4851';
% ops.imageGen_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_512_4_851';      % older version  

%ops.imageGen_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_1920_3_528';      % older version

ops.GS_z_factor = 50/39.7;  % scaling factor for meadowlark GS defocus to match effNA
ops.GS_num_iterations = 100; % number of iterations for meadowlark GS optimization
ops.random_superposition_seed = 0; % random_superposition: seed of the per-target random phases (0..4294967295; same phases as Python)

%% SLM specific params
SLM_params = [];
slm = struct();
slm.SLM_name = 'BNS1920';
slm.is_OD = 0;
slm.SDK_ver = '4857'; % 4857, 4851
slm.bit_depth = 12;
slm.height = 1152;
slm.width = 1920;
slm.lut_fname = 'linear_cut_940_1064.lut'; % linear_cut_940_1064.lut
slm.WFC_fname = '';          % wavefront correction file in the LUT folder ('' = none; WFC dropdown changes it)
slm.WFC_wavelength = [];      % nm it was measured at; [] = from "at<nm>" in the file name
%slm.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink OverDrive Plus\SDK';
slm.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_1920_4_857'; % Blink OverDrive Plus\SDK, SDK_1920_4_857, SDK_1920_3_528
slm.regions_use = {'Right half', 'Left half', 'Full SLM'};
SLM_params = f_sg_add_entry(SLM_params, 'SLM', slm);
%lut_fname =  'linear.lut'; %'photodiode_lut_comb_1064L_940R_64r_11_12_20_from_linear.txt';
%lut_fname =  'photodiode_lut_comb_1064L_940R_64r_11_12_20_from_linear.txt';
%lut_fname =  'photodiode_lut_940_1r_11_10_20_14h_37m_from_linear.lut';
%lut_fname =  'linear_cut_940_1064.lut';

slm = struct();
slm.SLM_name = 'BNS512OD'; % 901D with overdrive
slm.is_OD = 1;
slm.SDK_ver = '4851';
slm.bit_depth = 8;
slm.height = 512;
slm.width = 512;
slm.init_lut_fname = 'SLM_3329_20150303.txt'; % SLM_3329_20150303.txt; slm4317_test_regional.txt
slm.WFC_fname = '';          % wavefront correction file in the LUT folder ('' = none)
slm.WFC_wavelength = [];      % nm it was measured at; [] = from "at<nm>" in the file name
slm.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_512_4_851';
%slm.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_512_3_519';
slm.regions_use = {'Full SLM'};
SLM_params = f_sg_add_entry(SLM_params, 'SLM', slm);

slm = struct();
slm.SLM_name = 'BNS512'; % prairie 1
slm.is_OD = 0;
slm.SDK_ver = '4851';
slm.bit_depth = 8;
slm.height = 512;
slm.width = 512;
slm.lut_fname = 'slm4317_at1064_P8.lut';
slm.WFC_fname = '';          % wavefront correction file in the LUT folder ('' = none)
slm.WFC_wavelength = [];      % nm it was measured at; [] = from "at<nm>" in the file name
slm.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_512_4_851';
%slm.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_512_3_519';
slm.regions_use = {'Full SLM'};
SLM_params = f_sg_add_entry(SLM_params, 'SLM', slm);

slm = struct();
slm.SLM_name = 'BNS1024';     % slm6714 (from its WFC files); PLACEHOLDER values, check on the rig
slm.is_OD = 0;                % PLACEHOLDER
slm.SDK_ver = '4857';         % OverDrive Plus SDK here = 4.857 header; PLACEHOLDER
slm.bit_depth = 12;           % PLACEHOLDER (Meadowlark examples use 12)
slm.height = 1024;
slm.width = 1024;
slm.lut_fname = '1024x1024_linearVoltage.lut';   % PLACEHOLDER: Meadowlark's linear LUT, copy into the LUT folder
slm.WFC_fname = 'slm6714_at1064_75C_WFC.bmp';    % or slm6714_at940_75C_WFC.bmp
slm.WFC_wavelength = [];      % [] = from "at<nm>" in the file name
slm.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink OverDrive Plus\SDK';   % PLACEHOLDER
slm.regions_use = {'Full SLM'};
SLM_params = f_sg_add_entry(SLM_params, 'SLM', slm);

%% some default general params
% 20X olympus specific params
% ops.objective_mag = 20; %
% ops.effective_NA = 0.48; % 0.48 for 20x; 
% ops.FOV_size = 637.4; % in um

% determines the size of all radial patterns (defocus and zernike)
%ops.beam_diameter = 1152;   % in pixels, unused 
ops.objective_RI = 1.33;    % used in defocus functions
%ops.wavelength = 940;       % in nm    
ops.tube_length = 0.180;     % meters

ops.zoom = 1.2;

ops.NI_DAQ_dvice = 'dev2';
ops.NI_DAQ_counter_channel = 0;
ops.NI_DAQ_AI_channel = 0;
ops.NI_DAQ_AO_channel = 0;
ops.NI_DAQ_interface = 'auto';      % 'auto' = daq("ni") on MATLAB R2020a+ else daq.createSession; or force 'session' / 'daq'

ops.orbital_mag = 1;

%% objective list
objectives = [];
obj = struct();
obj.obj_name = '25X_fat';
obj.FOV_size = 497; % w orb 511; no orb 497
obj.magnification = 25;
obj.orbital = 1;
objectives = f_sg_add_entry(objectives, 'objective', obj);

obj = struct();
obj.obj_name = '20X_fat';
obj.FOV_size = 620; % w orb 637.4; no orb est 620
obj.magnification = 20;
obj.orbital = 1;
objectives = f_sg_add_entry(objectives, 'objective', obj);

%% specific SLM-region-objective combos params

%% 25x with BNS1920
region_params = [];
rp = struct();
rp.obj_name = '25X_fat';
rp.SLM_name = 'BNS1920';
rp.reg_name = 'Right half';
rp.wavelength = 940;
rp.phase_diameter = 1152;
rp.zero_outside_phase_diameter = true;
rp.beam_diameter = 1152;
rp.effective_NA = 0.632; %.632 no compensation 5/28/23 %0.615 5/8 new ao; 0.625; % 0.625 no orb with na corr; 0.632; % 0.635 on p2obj; no orb 0.632;  w orb 0.61; no orb 0.632 % 11/11/21 0.62  before 11/11/21 0.605;
rp.lut_correction_fname = 'photodiode_lut_940_slm5221_4_7_22_right_half_corr2_sub_region_interp_corr.mat';
rp.xyz_affine_tf_fname = 'xyz_calib_25x_maitai_11_11_21.mat';
rp.AO_correction_fname =  'AO_correction_25x_maitai_5_19_23.mat'; %'AO_correction_25x_maitai_4_16_23.mat'; % 'AO_correction_25x_maitai_11_21_21.mat';
rp.point_weight_correction_fname = [];
rp.xyz_offset = [0 0 0]; % baseline beam offset
rp.xy_over_z_offset = [-0.028 -0.01]; % no orb w na corr [-0.014 0.012]%no orb [-0.02 0.006]; worb[0.027 -0.012]; % axial beam offset by z
rp.zero_order_supp_phase = 5.51935; % in radians % 224 from [0 - 255]
rp.zero_order_supp_w = 0.26;
rp.beam_dump_xy = [-350, 0];
region_params = f_sg_add_entry(region_params, 'region_params', rp);

rp = struct();
rp.obj_name = '25X_fat';
rp.SLM_name = 'BNS1920';
rp.reg_name = 'Left half';
rp.wavelength = 1064;
rp.phase_diameter = 1152;
rp.zero_outside_phase_diameter = true;
rp.beam_diameter = 1152;
rp.effective_NA = 0.565; % 0.565 from 11/11/21% 0.51 before
rp.lut_correction_fname = 'photodiode_lut_1064_slm5221_4_7_22_left_half_corr2_sub_region_interp_corr.mat';
rp.xyz_affine_tf_fname = 'xyz_calib_25x_fianium_11_11_21.mat';
rp.AO_correction_fname = [];
rp.point_weight_correction_fname = 'Fianium_0z_4_10_22_pw_corr.mat';
rp.xyz_offset = [0 0 -6];  % baseline beam offset
rp.xy_over_z_offset = [-0.018 0.0095]; % axial beam offset by z
rp.zero_order_supp_phase = 0; % in radians % 224 from [0 - 255] 
rp.zero_order_supp_w = 0;
rp.beam_dump_xy = [-350, 0];
region_params = f_sg_add_entry(region_params, 'region_params', rp);

%% 20x with BNS1920
rp = struct();
rp.obj_name = '20X_fat';
rp.SLM_name = 'BNS1920';
rp.reg_name = 'Right half'; % imaging
rp.wavelength = 940;
rp.phase_diameter = 1152;
rp.zero_outside_phase_diameter = true;
rp.beam_diameter = 1152;
rp.effective_NA = 0.503; % 0.48 with orb; 0.503 no orb % 25x eff NA /25*20
rp.lut_correction_fname = 'photodiode_lut_940_slm5221_4_7_22_right_half_corr2_sub_region_interp_corr.mat';
rp.xyz_affine_tf_fname = 'xyz_calib_20x_maitai_z6_12_21_20.mat';
rp.AO_correction_fname = [];
rp.point_weight_correction_fname = [];
rp.xyz_offset = [0 0 0];
rp.xy_over_z_offset = [0 0]; % axial beam offset by z
rp.zero_order_supp_phase = 0; % in radians % 224 from [0 - 255] 
rp.zero_order_supp_w = 0;
rp.beam_dump_xy = [-350, 0];
region_params = f_sg_add_entry(region_params, 'region_params', rp);

rp = struct();
rp.obj_name = '20X_fat';
rp.SLM_name = 'BNS1920';
rp.reg_name = 'Left half'; % stimulation
rp.wavelength = 1064;
rp.phase_diameter = 1152;
rp.zero_outside_phase_diameter = true;
rp.beam_diameter = 1152;
rp.effective_NA = 0.415;
rp.lut_correction_fname = 'photodiode_lut_1064_slm5221_4_7_22_left_half_corr2_sub_region_interp_corr.mat';
rp.xyz_affine_tf_fname = 'xyz_calib_20x_fianium_z1_12_21_20.mat';
rp.AO_correction_fname = [];
rp.point_weight_correction_fname = [];
rp.xyz_offset = [0 0 -6];
rp.xy_over_z_offset = [0 0]; % axial beam offset by z
rp.zero_order_supp_phase = 0; % in radians % 224 from [0 - 255] 
rp.zero_order_supp_w = 0;
rp.beam_dump_xy = [-350, 0];
region_params = f_sg_add_entry(region_params, 'region_params', rp);

%% 25x with BNS512
rp = struct();
rp.obj_name = '25X_fat';
rp.SLM_name = 'BNS512';
rp.reg_name = 'Full SLM';
rp.wavelength = 1040;
rp.phase_diameter = 512;
rp.zero_outside_phase_diameter = true;
rp.beam_diameter = 512;
rp.effective_NA = 0.5; %
rp.lut_correction_fname = [];
rp.xyz_affine_tf_fname = [];
rp.AO_correction_fname = [];
rp.point_weight_correction_fname = [];
rp.xyz_offset = [0 0 0]; % baseline beam offset
rp.xy_over_z_offset = [0 0]; % axial beam offset by z
rp.zero_order_supp_phase = 0; % in radians % 224 from [0 - 255] 
rp.zero_order_supp_w = 0;
rp.beam_dump_xy = [0, 0];
region_params = f_sg_add_entry(region_params, 'region_params', rp);

%% 25x with BNS512 overdrive plus

rp = struct();
rp.obj_name = '25X_fat';
rp.SLM_name = 'BNS512OD';
rp.reg_name = 'Full SLM';
rp.wavelength = 1040;
rp.phase_diameter = 512;
rp.zero_outside_phase_diameter = true;
rp.beam_diameter = 512;
rp.effective_NA = 0.5; 
rp.lut_correction_fname = [];
rp.xyz_affine_tf_fname = [];
rp.AO_correction_fname = [];
rp.point_weight_correction_fname = [];
rp.xyz_offset = [0 0 0]; % baseline beam offset
rp.xy_over_z_offset = [0 0]; % axial beam offset by z
rp.zero_order_supp_phase = 0; % in radians % 224 from [0 - 255] 
rp.zero_order_supp_w = 0;
rp.beam_dump_xy = [0, 0];
region_params = f_sg_add_entry(region_params, 'region_params', rp);

%% 25x with BNS1024 (PLACEHOLDER optics, check on the rig)

rp = struct();
rp.obj_name = '25X_fat';
rp.SLM_name = 'BNS1024';
rp.reg_name = 'Full SLM';
rp.wavelength = 1064;     % PLACEHOLDER (matches the at1064 WFC)
rp.phase_diameter = 1024;
rp.zero_outside_phase_diameter = true;
rp.beam_diameter = 1024;
rp.effective_NA = 0.5;    % PLACEHOLDER
rp.lut_correction_fname = [];
rp.xyz_affine_tf_fname = [];
rp.AO_correction_fname = [];
rp.point_weight_correction_fname = [];
rp.xyz_offset = [0 0 0]; % baseline beam offset
rp.xy_over_z_offset = [0 0]; % axial beam offset by z
rp.zero_order_supp_phase = 0; % in radians % 224 from [0 - 255]
rp.zero_order_supp_w = 0;
rp.beam_dump_xy = [0, 0];
region_params = f_sg_add_entry(region_params, 'region_params', rp);

%% default directories

if ~exist('GUI_dir', 'var')
     GUI_dir = fileparts(mfilename('fullpath'));
end
ops.GUI_dir = GUI_dir;
 
% where to save outputs
ops.calibration_dir = [ops.GUI_dir '\..\SLM_calibration'];
ops.save_dir = [ops.GUI_dir '\..\SLM_outputs'];

% GUI subdirectories (lut_dir, xyz / AO / point-weight calibration, custom phase, pattern editor, save_* dirs)
ops = f_sg_ops_dirs(ops);
for par = 1:numel(SLM_params)
    SLM_params(par).lut_dir = ops.lut_dir;
end

% directory from microscope computer where frames are saved during AO optimization
ops.AO_recording_dir = ''; % E:\data\SLM\AO\12_4_20\zernike_100um_1modes-001

%% defauld regions list
region_list = [];
reg = struct();
reg.reg_name = 'Right half';
reg.height_range = [0, 1];
reg.width_range = [0.5, 1];
region_list = f_sg_add_entry(region_list, 'region', reg);

reg = struct();
reg.reg_name = 'Left half';
reg.height_range = [0, 1];
reg.width_range = [0, 0.5];
region_list = f_sg_add_entry(region_list, 'region', reg);

reg = struct();
reg.reg_name = 'Full SLM';
reg.height_range = [0, 1];
reg.width_range = [0, 1];
region_list = f_sg_add_entry(region_list, 'region', reg);


%% default xyz pattern - regions
% xyz_pts formats: [x y z]; [x y z weight]; [pat x y z weight]
xyz_patterns = [];
pat = struct();
pat.pat_name = 'Multiplane';
pat.xyz_pts = [8 0 -50;...
                             0 8 -25;...
                             8 0 0;...
                             0 8 25;...
                             8 0 50;];
pat.SLM_region = 'Right half';
xyz_patterns = f_sg_add_entry(xyz_patterns, 'pattern', pat);

pat = struct();
pat.pat_name = 'Multiplane2';
pat.xyz_pts = [0 0 -250;...
                             0 0 -200;...
                             0 0 -150;...
                             0 0 -100;...
                             0 0 -50;...
                             0 0 0;...
                             0 0 50;...
                             0 0 100;...
                             0 0 150;...
                             0 0 200;...
                             0 0 250];
pat.SLM_region = 'Right half';
xyz_patterns = f_sg_add_entry(xyz_patterns, 'pattern', pat);

pat = struct();
pat.pat_name = 'Stim';
pat.xyz_pts = [8 0 0];
pat.SLM_region = 'Left half';
xyz_patterns = f_sg_add_entry(xyz_patterns, 'pattern', pat);

%% 
pw_calibration.smooth_std = 1;
pw_calibration.min_thresh = 0.3;
pw_calibration.pw_sqrt = 1;

%% ao default params

AO_params.min_Zn = 0;
AO_params.max_Zn = 5;
AO_params.w_range = 1.5;
AO_params.num_w_steps = 13;
AO_params.w_spline_sm_param = 0.5;
AO_params.w_reg_factor = 0.003;
AO_params.reg_subtract_bg = 0;          % 1: weighting on the signal above the bead-window background (weight regulariser + bead centre prior); 0 = as before
AO_params.centre_prior_sigma = Inf;     % px: bead centre = brightest point weighted by exp(-d^2/2s^2) from the window centre (a neighbour must be brighter to win); Inf = brightest pixel, as before
AO_params.ignore_spherical = 1;
AO_params.scans_per_mode = 4;
AO_params.verify_min_change = -Inf;     % Sequential: keep a fix only if verify after/before - 1 >= this (e.g. -0.02 tolerates a 2% drop, 0 rejects any drop); -Inf = keep all
AO_params.default_AO_scan_path = '\\PRAIRIE2000\p2f\Yuriy\SLM\PSF\AO_optimization-001';
AO_params.Optimization_method = 'Sequential';
AO_params.refocus_every_n_frames = 200;
AO_params.refocus_dist = 10;
AO_params.refocus_num_steps = 11;
AO_params.refocus_spline_sm_param = 0.3;
AO_params.scan_all_corr_every_n_frames = 500;
AO_params.decrease_grad_n_times = 0;
AO_params.num_iterations = 100;
AO_params.bead_win_size = 80;
AO_params.post_scan_delay = 0.8;
AO_params.trigger_miss_timeout_s = 0;   % Trigger timeout field: no EOF this long after a trigger -> resend (needs DAQ counter); 0 = never resend, only report
AO_params.trigger_max_resends = 5;      % then stop: microscope not responding
AO_params.frames_per_trigger = 0;       % EOFs per trigger (= averages if PrairieView sends one per raw frame); 0 = unknown, wait for the first only
AO_params.scan_type = 'Per frame trigger (no counter)';  % default of the Scan type dropdown: 'Per frame trigger (no counter)', 'Per frame trigger', 'Batch T-series', 'Free-running T-series'
AO_params.frames_per_pattern = 16;      % T-series modes: raw frames per pattern, averaged by the GUI (PrairieView averaging off)
AO_params.drop_first_frames = 1;        % T-series modes: frames dropped after each SLM switch (settling)
AO_params.tseries_frames = 100;         % Batch T-series: frames per T-series, the same number as in PrairieView (last one is padding)
AO_params.fit_ao_method = 'linearinterp'; % linearinterp, smoothingspline
AO_params.fit_spline_sm_param = 0.5;
AO_params.fit_save_weights = 1;
AO_params.constrain_z0 = 0;
AO_params.compensate_z = 1;
AO_params.z_comp_thresh = 190; % in um
AO_params.ignore_0 = 0;
AO_params.plot_fit = 1;
AO_params.plot_extra = 0;
AO_params.ignore_all_spherical = 0;

%% save stuff
ops.objectives = objectives;
ops.SLM_params = SLM_params;
ops.region_params = region_params;
ops.region_list = region_list;
ops.xyz_patterns = xyz_patterns;
ops.pw_calibration = pw_calibration;
ops.AO_params = AO_params;

%% this rig's own settings: f_SLM_local_ops.m in the GUI folder, if there (git-ignored; examples\f_SLM_local_ops_example.m)
ops = f_sg_apply_local_ops(ops);

end