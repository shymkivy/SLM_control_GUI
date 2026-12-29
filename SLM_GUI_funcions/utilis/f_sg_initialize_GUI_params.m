function f_sg_initialize_GUI_params(app)
ops = app.SLM_ops;

%% update lut corrections
params_to_init = {'lut_correction_fname', 'xyz_affine_tf_fname',...
                   'AO_correction_fname', 'point_weight_correction_fname',...
                   'lut_correction_data', 'AO_wf', 'pw_corr_data'};
                               
for n_par = 1:numel(params_to_init)
    if ~isfield(app.region_obj_params, params_to_init{n_par})
        app.region_obj_params(1).(params_to_init{n_par}) = [];
    end
end

if ~isfield(app.region_obj_params, 'xyz_affine_tf_mat')
    for n_reg = find(f_sg_cur_params_mask(app))      % SLM in use only (store holds every SLM)
        app.region_obj_params(n_reg).xyz_affine_tf_mat = diag(ones(3,1));
    end
end

% first check if files exist
files_to_check = {'xyz_affine_tf_fname', 'xyz_corrections_list';...
                  'AO_correction_fname', 'AO_corrections_list';...
                  'point_weight_correction_fname', 'pw_corrections_list'};

for n_reg = find(f_sg_cur_params_mask(app))      % SLM in use only (store holds every SLM)
    temp_fname = app.region_obj_params(n_reg).lut_correction_fname;
    temp_list = app.lut_corrections_list(:,1);
    if ~isempty(temp_fname)
        if ~sum(strcmpi(temp_fname, temp_list))      % kept: belongs to another LUT, back when it is selected
            fprintf('Region ''%s'' (%s, %s): LUT correction ''%s'' is not in the %s corrections: none for this LUT\n', ...
                app.region_obj_params(n_reg).reg_name, app.region_obj_params(n_reg).SLM_name, ...
                app.region_obj_params(n_reg).obj_name, temp_fname, app.SLM_ops.SLM_params_use.lut_fname);
        end
    end
    
    for n_fil = 1:size(files_to_check,1)
        temp_fname = app.region_obj_params(n_reg).(files_to_check{n_fil,1});
        temp_list = app.SLM_ops.(files_to_check{n_fil,2})(:,1);
        if ~isempty(temp_fname)
            if ~sum(strcmpi(temp_fname, temp_list))
                disp(['File ' temp_fname ' not found']);
                app.region_obj_params(n_reg).(files_to_check{n_fil,1}) = [];
            end
        end
    end
end

for n_reg = find(f_sg_cur_params_mask(app))      % SLM in use only (store holds every SLM)
    app.region_obj_params(n_reg).lut_correction_data = f_sg_get_corr_data(app, app.region_obj_params(n_reg).lut_correction_fname);
    app.region_obj_params(n_reg).xyz_affine_tf_mat = f_sg_compute_xyz_affine_tf_mat_reg(app, app.region_obj_params(n_reg));
    app.region_obj_params(n_reg).AO_wf = f_sg_AO_compute_wf(app, app.region_obj_params(n_reg));
    app.region_obj_params(n_reg).pw_corr_data = f_sg_compute_pw_corr(app, app.region_obj_params(n_reg));
end

%%

app.XYZpatalgotithmDropDown.Items = {'superposition', 'random_superposition', 'global_GS_Meadowlark', 'random_superposition_WallerLab', 'global_GS_WallerLab', 'NOVO_CGH_VarI_WallerLab', 'NOVO_CGH_VarIEuclid_WallerLab', 'NOVO_CGH_2PEuclid_WallerLab'}; % , 'global_GS'
app.ImageGenverEditField.Value = 'none';
app.TriggertypeDropDown.Items = {'Trigger to GUI', 'Trigger to SLM', 'Trigger to both'};

AO_params = app.SLM_ops.AO_params;

% AO acquisition (f_sg_AO_acquire_frames)
app.ScantypeDropDown.Items = {'Per frame trigger (no counter)', 'Per frame trigger', 'Batch T-series', 'Free-running T-series'};
app.ScantypeDropDown.Value = 'Per frame trigger (no counter)';
if isfield(AO_params, 'scan_type')
    app.ScantypeDropDown.Value = AO_params.scan_type;
end
app.TriggertimeoutEditField.Limits = [0 Inf];
app.TriggertimeoutEditField.Value = 0;
if isfield(AO_params, 'trigger_miss_timeout_s')
    app.TriggertimeoutEditField.Value = AO_params.trigger_miss_timeout_s;
end
app.TriggertimeoutEditField.Tooltip = {'Seconds without an EOF after a trigger before it is resent (scan types with the DAQ counter only).', ...
    '0 = never resend: waits and prints a message every 5 s (safe for long averaged frames).', ...
    'Set it longer than one triggered frame, e.g. 2x the "longest trigger -> EOF" printed per batch.'};
app.ScantypeDropDown.Tooltip = {'Per frame trigger (no counter): 1 trigger per pattern, PrairieView averages, post scan delay only (original)', ...
    'Per frame trigger: same, each trigger also waits for the EOF on the DAQ counter (Trigger timeout)', ...
    'Batch T-series: 1 trigger per T-series (tseries_frames in default ops, averaging off), SLM switches on EOF', ...
    'Free-running T-series: one T-series for the whole run, SLM switches on EOF (needs the raw-data reader, not yet)', ...
    'All but Per frame trigger (no counter) need the DAQ counter + EOF cable; settings: AO_params in f_SLM_default_ops.m'};
um_tip = ' (um, as the XYZ table: converted with the region''s XYZ calibration scale; no calibration = SLM units)';
app.DiskradiusumEditField.Tooltip = ['Disk radius around each point when Make disks is on' um_tip];
app.pointsizeumEditField.Tooltip = ['Radius around each point summed for the intensity estimate / weight optimization (EI Method Disk only)' um_tip];
if isprop(app, 'OptimizerDropDown')                       % items set here so the .mlapp needs no edits to change them
    app.OptimizerDropDown.Items = {'Incoherent', 'Basic', 'Phases + weights'};   % simplest first
    app.OptimizerDropDown.Value = 'Basic';
    app.OptimizerDropDown.Tooltip = {'Point-weight optimizer run by Optimize on the Scope.', ...
        ['Incoherent: instant, a formula, no interference: W^2 ~ I_targ1P / (aperture x PW) (spots with depth or ' ...
         'Zero outside only get the pupil''s light); across: the level and each dump''s W by formula. Right for random ' ...
         'patterns of several spots (~5-10 %), wrong for grids, lines and a few unequal spots. I_est afterwards by the EI Method.'], ...
        'Basic: the original, W only (measures by Disk; with EI Method Incoherent too, said).', ...
        'Phases + weights: GSW, then fmincon on each spot''s W and phase (theta column); evens out grids and lines. Needs the Optimization Toolbox.', ...
        'See README > Point-weight optimizer.'};
end
if isprop(app, 'ScopeDropDown')                             % Optimize's scope (f_sg_pwo_optimize), as the Python GUI
    app.ScopeDropDown.Items = {'Within patterns', 'Within selected patterns', 'Across patterns'};
    app.ScopeDropDown.Value = 'Within patterns';
    app.ScopeDropDown.Tooltip = {'What Optimize balances:', ...
        'Within patterns: every pattern group on its own (its spots to their I_targ ratios); beam-dump rows held.', ...
        'Within selected patterns: only the groups of the selected table rows.', ...
        ['Across patterns: every spot of every group at one level (the most demanding spot''s), each group''s ' ...
         'extra light to a beam-dump row at the region''s beam dump (Idx 999).']};
end
if isprop(app, 'OptimizeButton')
    app.OptimizeButton.Tooltip = ['Run the Optimizer on the Scope: writes W_est (and theta), I_est and, across, the ' ...
        'beam-dump rows. Incoherent: instant (a formula); Basic: MATLAB''s original; Phases + weights: needs the ' ...
        'Optimization Toolbox.'];
end
% XYZ tab: estimate, the two 2P boxes, pattern groups (12-29: groups are saved automatically, f_sg_state_autosave)
app.EstimateIntensityButton.Tooltip = ['Fill I_est for every pattern of the table by the EI Method (Incoherent: a ' ...
    'formula; Disk / Centre field: each pattern''s hologram as uploaded, no AO, simulated), x the point-weight map ' ...
    'at each spot while Apply PW correction is on (PW^2 for I_est = I^2). Units: ~ the fraction of the SLM''s light.'];
app.I_targI22PCheckBox.Tooltip = ['I_targ is a 2P intensity: the 1P light wanted is sqrt(I_targ), so W_est = ' ...
    'I_targ^(1/4) (off: W_est = sqrt(I_targ)). Toggling moves the rows on the rule to the new rule; optimized / typed ' ...
    'rows keep their W (optimize again); beam-dump rows show I_targ = W^4 (2P) / W^2.'];
app.I_estI22PCheckBox.Tooltip = ['I_est as a 2P signal: each spot''s light squared x its spot-shape factor ' ...
    '(Disk: sum of I^2 over its pixels), x PW^2 with Apply PW. Basic also optimizes in these units.'];
app.AddgroupButton.Tooltip = ['New pattern group = the table as it is now, named by the Group name field (unique), ' ...
    'for the Current region. Saved automatically (SLM_GUI_saved_state.mat).'];
app.SavegroupButton.Tooltip = ['Store the table (and the Group name field: renames it) into the shown group. Saved ' ...
    'automatically; a group defined in the ops files keeps this until the GUI closes (save it under a new name to keep it).'];
app.DeletegroupButton.Tooltip = ['Delete the shown group (one is always kept). Saved automatically; a group defined ' ...
    'in the ops files comes back at the next start.'];
app.GroupnameEditField.Tooltip = 'Name used by Add group (a new group) and Save group (renames the shown one); must be unique.';
app.PatterngroupDropDown.Tooltip = ['The pattern group shown in the table (groups for a region this SLM doesn''t ' ...
    'use are skipped). Groups come from the ops files plus the ones added in the GUI (saved state).'];
% XYZ tab: table rows, view / upload, fft view options, the custom point panel (12-29: every control has a tooltip)
app.ClearallButton.Tooltip = 'Empty the table (the shown group is unchanged until Save group).';
app.RemoveselectedButton.Tooltip = 'Delete the selected table row (the first one selected); Save group keeps it.';
app.SavecurrentXYZmatButton.Tooltip = ['Save a .mat snapshot (asks where; default the save folder): the table, every ' ...
    'pattern group, the current SLM phase (+ corrected, + LUT) and the region params. For the record; not loaded back.'];
app.patterneditorButton.Tooltip = ['Open the pattern editor: place points on an image / Z-stack, make groups of ' ...
    'points (Save groups there keeps them with the pattern group).'];
app.ViewselectedphaseButton.Tooltip = ['Show the hologram of the selected row''s point alone, as Upload would make it ' ...
    '(XYZ calibration, Apply AO + Compensate z as set; turn Apply XYZ calibration off to see the typed coordinates).'];
app.ViewselectedphasefftButton.Tooltip = ['Show the focal plane (|FFT|) of the selected row''s point alone at the fft ' ...
    'defocus depth; with an AO file, the sample aberration (-AO) is included, so Apply AO shows the corrected spot.'];
app.ViewselectedpatternButton.Tooltip = 'Show the hologram of the whole pattern the selected row belongs to, as Upload would make it.';
app.ViewselectedpatternfftButton.Tooltip = ['Show the focal plane (|FFT|) of the selected row''s whole pattern at the ' ...
    'fft defocus depth (sample aberration = -AO when an AO file is loaded).'];
app.UploadselectedphaseButton.Tooltip = 'Upload the hologram of the selected row''s point alone to the SLM (current region).';
app.UploadselectedpatternButton.Tooltip = 'Upload the hologram of the selected row''s whole pattern to the SLM (current region).';
app.fftdefocusumEditField.Tooltip = 'Depth (um) at which the fft views show the focal plane (0 = the focal plane).';
app.fftampsquaredCheckBox.Tooltip = 'fft views: show |F|^2 (intensity) instead of |F| (amplitude).';
app.fftzoomed20xCheckBox.Tooltip = 'Not used: its zoom is switched off in the code (f_sg_view_hologram_fft); has no effect.';
app.MakedisksCheckBox.Tooltip = ['Each target becomes a filled disk of Disk radius instead of a point (holograms and ' ...
    'uploads); with any target with depth or AO, the whole pattern is 0 outside the pupil.'];
app.XdisplacementEditField.Tooltip = 'Custom points: X (um), one value or a list (e.g. 0 10 20); a single value is used for every point.';
app.YdisplacementEditField.Tooltip = 'Custom points: Y (um), one value or a list; a single value is used for every point.';
app.ZoffsetumEditField.Tooltip = 'Custom points: Z (um), one value or a list; a single value is used for every point.';
app.IntensitytargetEditField.Tooltip = 'Custom points: I_targ, one value or a list (2P with the I_targ 2P box).';
app.WeightEditField.Tooltip = 'Custom points: W (amplitude weight) used by View / Upload Hologram, one value or a list.';
app.PatternnumberEditField.Tooltip = 'Add to hologram: the Pattern of the new rows, one value or one per point.';
app.AddtohologramButton.Tooltip = 'Add the custom points as new table rows (next Idx, the Pattern number above).';
app.ViewHologramButtonMultiplane.Tooltip = 'Show the hologram of the custom points (as Upload would make it), without adding them.';
app.UploadHologramButton.Tooltip = 'Upload the hologram of the custom points to the SLM (current region), without adding them.';
if isprop(app, 'PlotestimationCheckBox')
    app.PlotestimationCheckBox.Tooltip = ['Estimate intensity with EI Method Disk: per pattern, a figure per depth of ' ...
        'the simulated focal plane with each spot''s point-size pixels in red, and one of the spots'' light ' ...
        '(Incoherent and Centre field: no figures).'];
end
if isprop(app, 'PlotwoptimizationCheckBox')
    app.PlotwoptimizationCheckBox.Tooltip = ['Optimizer Basic: per pattern, its error and step size per iteration, and ' ...
        'the spots before / after vs their targets (Incoherent and Phases + weights print a report instead).'];
end
if isprop(app, 'EstimateAutoCheckBox')
    app.EstimateAutoCheckBox.Tooltip = ['Re-estimate I_est by itself (all patterns, the EI Method) after a table edit, ' ...
        'Set I_targ = 1, the I_targ 2P box, a pattern group shown, or the EI Method / point size / I_est 2P. MATLAB ' ...
        'waits while it runs: instant with Incoherent, ~0.1-1 s per pattern with Centre field, seconds with Disk ' ...
        '(the time is printed). Optimize writes its own I_est.'];
end
if isprop(app, 'EIMethodDropDown')
    app.EIMethodDropDown.Items = {'Incoherent (split by I_targ)', 'Disk', 'Centre field'};   % simplest first
    app.EIMethodDropDown.Value = 'Disk';
    app.EIMethodDropDown.Tooltip = {'How each spot''s light is measured: Estimate intensity (I_est) and Phases + weights (its reports too).', ...
        ['Incoherent (split by I_targ): the light without interference, divided over the pattern''s spots: of the focal ' ...
         'light |sum E_k|^2 only sum |E_k|^2 is kept (the cross terms, the interference, dropped). Spot = its share by W^2 ' ...
         '(= I_targ1P on the rule) x its aperture (spots with depth or Zero outside: the beam''s energy inside the pupil, ' ...
         'with the Gaussian beam box; else 1) x pi/4 with 2+ spots. No simulation, instant. Shows the power between ' ...
         'patterns and depths, not a pattern''s balance (~5-10 % for random points, 0.1-3x off on grids and lines). ' ...
         'Patterns with optimized phases (theta): Centre field. Optimizers: Basic measures by Disk, Phases + weights by Centre field. ' ...
         'After Basic, judge its W with Disk or Centre field: Incoherent misreads them (Basic raises W to fight interference, ' ...
         'which the formula can''t see, so evenly balanced spots look uneven).'], ...
        'Disk (MATLAB): the simulated focal plane''s light within Point size of each target. The FFT samples a spot ~1 pixel wide, so the sum changes with where the spot falls between pixels (~6 % at a 3-pixel radius, 9-15 % at 1-2).', ...
        'Centre field: the field at each target''s exact centre x its spot shape (Di Leonardo 2007): no point size, no pixel grid, faster. A spot with depth (or Zero outside on) is made by the pupil only; the flat light around it goes to the (blocked) zero order.', ...
        'I_est = I^2 (2P) with Centre field: the 1P value squared x the spot''s int(I^2)/(int I)^2.', ...
        'Basic uses Disk only (refused on Centre field).'};
end

app.MinZnEditField.Value = AO_params.min_Zn;
app.MaxZnEditField.Value = AO_params.max_Zn;
app.WeightrangeEditField.Value = AO_params.w_range;
app.NumwstepsEditField.Value = AO_params.num_w_steps;
app.WsplinesmparamEditField.Value = AO_params.w_spline_sm_param;
app.WregfactorEditField.Value = AO_params.w_reg_factor;
app.AOignoresphericalmodeCheckBox.Value = AO_params.ignore_spherical;
app.ScanspermodeEditField.Value = AO_params.scans_per_mode;
app.ScanframesdirpathEditField.Value = AO_params.default_AO_scan_path;
app.RefocuseverynframesEditField.Value = AO_params.refocus_every_n_frames;
app.RefocusdistumEditField.Value = AO_params.refocus_dist;
app.RefocusnumstepsEditField.Value = AO_params.refocus_num_steps;
app.RefocussplinesmparamEditField.Value = AO_params.refocus_spline_sm_param;
app.ScanallcorreverynframesEditField.Value = AO_params.scan_all_corr_every_n_frames;
app.DecresegradntimesEditField.Value = AO_params.decrease_grad_n_times;
app.AcceptanceminthreshEditField.Value = -Inf;      % off (keep all) if the ops file predates it
if isfield(AO_params, 'verify_min_change')
    app.AcceptanceminthreshEditField.Value = AO_params.verify_min_change;
end
app.NumiterationsSpinner.Value = AO_params.num_iterations;
app.BeadwindowsizeEditField.Value = AO_params.bead_win_size;
app.PostscandelayEditField.Value = AO_params.post_scan_delay;

app.OptimizationmethodDropDown.Items = {'Sequential', 'Sequential gradient', 'Full gradient', 'Grid search'};
app.OptimizationmethodDropDown.Value = AO_params.Optimization_method;

app.FitmethodDropDown.Items = {'poly1_constrain_z0', 'Poly1', 'Poly2', 'Spline', 'smoothingspline', 'linearinterp'};
app.FitmethodDropDown.Value = AO_params.fit_ao_method;
app.splinesmparam01EditField.Value = AO_params.fit_spline_sm_param;
app.save_fit_weightsCheckBox.Value = AO_params.fit_save_weights;
app.Constrainz0CheckBox.Value = AO_params.constrain_z0;
app.ZcompthreshumEditField.Value = AO_params.z_comp_thresh;
app.CompensatezCheckBox.Value = AO_params.compensate_z;
app.Ignore0CheckBox.Value = AO_params.ignore_0;
app.PlotfitCheckBox.Value = AO_params.plot_fit;
app.PlotextraCheckBox.Value = AO_params.plot_extra;
app.IgnoreallsphericalCheckBox.Value = AO_params.ignore_all_spherical;

%% xyz table
app.UIImagePhaseTable.ColumnName = app.GUI_ops.table_var_names;
app.UIImagePhaseTable.ColumnEditable = true(1, numel(app.GUI_ops.table_var_names));
app.UIImagePhaseTable.ColumnEditable(7) = 0;
app.UIImagePhaseTable.ColumnEditable(strcmp(app.GUI_ops.table_var_names, 'theta')) = 0;
app.UIImagePhaseTable.ColumnWidth = {50, 68, 63, 63, 63, 63, 63, 63, 45};
app.UIImagePhaseTable.Tooltip = sprintf(['XYZ targets: Pattern groups rows into one hologram; X / Y / Z in um; ' ...
    'I_targ the wanted intensity; I_est the estimate; W_est the weight used by uploads and scans. Typing I_targ ' ...
    'sets W_est = sqrt(I_targ1P); typing W_est sets I_targ = W^2 (W^4 with the I_targ 2P box).\n' ...
    'theta (read only): the spot''s phase set by Phases + weights (rad; only the differences between spots ' ...
    'matter; 0 = none). Used by Superposition / random superposition uploads and scans; reset to 0 when the ' ...
    'spot moves, I_targ is typed or W_est goes back to the rule (Set I_targ = 1, Basic optimizers).']);
if isprop(app, 'SetI_Targ1Button')
    app.SetI_Targ1Button.Tooltip = ['Every spot the same target, no optimization: I_targ = 1 in every row, W_est from ' ...
        'the rule (sqrt(I_targ1P) = 1), theta 0, and the beam-dump rows removed. The whole table; Save the pattern ' ...
        'group to keep it (re-picking the group undoes it).'];
end

f_sg_pat_update(app, 1);
app.PatternDropDownCtr.Items = [{'None'}, app.xyz_patterns.pat_name];
app.PatternDropDownAI.Items = [{'None'}, app.xyz_patterns.pat_name];

%%
app.ObjectiveRIEditField.Value = ops.objective_RI;
app.TubelengthEditField.Value = ops.tube_length;

app.NIDAQdeviceEditField.Value = ops.NI_DAQ_dvice;
app.DAQcounterchannelEditField.Value = ops.NI_DAQ_counter_channel;
app.DAQAIchannelEditField.Value = ops.NI_DAQ_AI_channel;
app.DAQAOchannelEditField.Value = ops.NI_DAQ_AO_channel;

app.GSnumiterationsEditField.Value = ops.GS_num_iterations;
app.GSzfactorEditField.Value = ops.GS_z_factor;

%%
% blank
app.BlankPixelValueEditField.Value = 0;

% Fresnel lens (centre / radius: f_sg_init_slm_buffers)
app.FresPowerEditField.Value = 1;
app.FresCylindricalCheckBox.Value = 1;
app.FresHorizontalCheckBox.Value = 0;

% Blazed grating
app.BlazPeriodEditField.Value = 127;
app.BlazIncreasingCheckBox.Value = 1;
app.BlazHorizontalCheckBox.Value = 0;

% Stripes
app.StripePixelPerStripeEditField.Value = 8;
app.StripePixelValueEditField.Value = 0;
app.StripeGrayEditField.Value = 127;

%%
% current regional buffer
app.GUI_buffer.current_SLM_coord = [];
app.GUI_buffer.current_region = [];
app.GUI_buffer.current_holo_phase = [];
app.GUI_buffer.current_AO_phase = [];
app.GUI_buffer.current_holo_phase_corr = [];
app.GUI_buffer.current_SLM_phase = [];
app.GUI_buffer.current_SLM_phase_corr = [];
app.GUI_buffer.current_SLM_phase_corr_lut = [];

f_sg_pat_save(app);

% AO zernike table
app.ZernikeListTable.Data = table();
f_sg_AO_fill_modes_table(app);
f_sg_LUT_update_total_frames(app);

% initialize af matrix
app.ApplyXYZcalibrationButton.Value = 1;
f_sg_apply_xyz_calibration(app);

app.ApplyAOcorrectionButton.Value = 1;
f_sg_apply_AO_correction_button(app);

app.ApplyPWcorrectionButton.Value = 1;
f_sg_apply_PW_correction_button(app);

% SLM-size fields, blank image, phase buffers, upload pointer, gh preview, current coord (also on SLM switch)
f_sg_init_slm_buffers(app);

clim_x = linspace(app.UIAxesGenerateHologram.CLim(1), app.UIAxesGenerateHologram.CLim(2), size(app.UIAxesGenerateHologram.Colormap,1))/pi;
clim_im = reshape(app.UIAxesGenerateHologram.Colormap, [1 size(app.UIAxesGenerateHologram.Colormap,1) 3]);

app.SLM_image_gh_climits = imagesc(app.UIAxesColorLimits, clim_x, [], clim_im);
axis(app.UIAxesColorLimits, 'tight');

app.current_SLM_AO_Image = [];

if ~exist(ops.save_AO_dir, 'dir')
    mkdir(ops.save_AO_dir);
end

if ~exist(ops.save_patterns_dir, 'dir')
    mkdir(ops.save_patterns_dir);
end

if ~exist(ops.custom_phase_dir, 'dir')
    mkdir(ops.custom_phase_dir);
end
app.ImagepathEditField.Value = [ops.custom_phase_dir '\'];

if ~exist(ops.pattern_editor_dir, 'dir')
    mkdir(ops.pattern_editor_dir);
end

% initialize DAQ
f_sg_initialize_DAQ(app);
%

end