function f_sg_gui_startup(app, GUI_dir)

[ver_str, ver_info] = f_sg_version();
app.UIFigure.Name = ['SLM GUI - ' ver_str];
fprintf('SLM GUI %s\n', ver_info.full);     % commit + date for the record

%% add all paths inside functions folder

%addpath(genpath([app.SLM_ops.GUI_dir '\SLM_GUI_funcions']));
% list1 = dir([app.SLM_ops.GUI_dir '\SLM_GUI_funcions']);
% for n_ls = 1:numel(list1)
%     if ~strcmpi(list1(n_ls).name, '..') && ~strcmpi(list1(n_ls).name, '.')
%         if list1(n_ls).isdir
%             addpath([app.SLM_ops.GUI_dir '\SLM_GUI_funcions\' list1(n_ls).name]);
%         end
%     end
% end

%%
if ~f_sg_has_curvefit()
    warning('Curve Fitting Toolbox not found (or not licensed) in MATLAB %s. Simple fits (poly1/poly2/spline/linearinterp) use base MATLAB; smoothingspline/gauss1 fail (AO scan analysis, AO refocus, LUT calibration s23).', version('-release'));
end

%%
app.SLM_ops = f_SLM_default_ops(GUI_dir);
f_sg_saved_state_file(GUI_dir);      % first run after the 12-01 rename: an old SLM_GUI_local_ops.mat -> SLM_GUI_saved_state.mat

%% create calibration dirs
ops = app.SLM_ops;

for dir1 = {ops.lut_dir, ops.xyz_calibration_dir, ops.AO_correction_dir, ops.point_weight_correction_dir}
    if ~exist(dir1{1}, 'dir')
        fprintf('Creating dir: %s\n', dir1{1});
        mkdir(dir1{1});
    end
end

%% load lut lists
f_sg_load_default_ops(app);
f_sg_load_calibration(app);
f_sg_reg_update(app);

app.SLM_ops = f_SLM_initialize(app.SLM_ops, ~app.SLM_ops.lut_missing);   % LUT not found: not activated (f_sg_set_lut)
if app.SLM_ops.sdkObj.SDK_created
    app.ActivateSLMButton.Value = 1;
    app.ActivateSLMLamp.Color = [0.00,1.00,0.00];
end
f_sg_initialize_GUI_params(app);
app.modestofitEditField.Tooltip = ['Modes to fit vs depth, as OSA Zernike numbers from 0 (as the Plot fit legend; ' ...
    '3 = (2,-2) astigmatism, 4 = defocus, 12 = spherical), e.g. 3 5 7, 3:10 or 3:2:11. Only these get a fitted ' ...
    'weight. Empty = all measured modes. AO files store index = number + 1'];
refocus_tip = ['AO optimization refocus: z range scanned around the bead (dist) in num steps. ' ...
    'Refocus dist 0 or num steps 1 = no refocus (the bead z is not followed; the run has no defocus ' ...
    'compensation data and is left out of that fit in AO_correction_fit)'];
app.RefocusdistumEditField.Tooltip = refocus_tip;
app.RefocusnumstepsEditField.Tooltip = refocus_tip;
app.AcceptanceminthreshEditField.Tooltip = ['Sequential: keep a mode''s fix only if the verify scan after it changes ' ...
    'the bead intensity by at least this fraction (after/before - 1). -0.02 tolerates a 2% drop, 0 rejects any ' ...
    'drop, 0.01 keeps only gains of 1% or more; -Inf keeps every fix (as before). A rejected fix is taken off ' ...
    '(good_correction 0, change in ao_data.verify_change); the step size and the layer check are unchanged'];

% the saved state (GUI additions on top of the ops files): loaded here, written automatically after additions
% (f_sg_state_autosave); a failed load is said and blocks the saves that would overwrite the file (12-29)
try
    f_sg_state_load(app);
    app.SLM_ops.state_ready = true;                          % auto-saves from here on
catch err
    app.SLM_ops.state_ready = false;
    fprintf(2, 'Saved state: not loaded: %s\nAdditions made in this session will NOT be saved (fix or move %s and restart)\n', ...
        err.message, f_sg_saved_state_file(app.SLM_ops.GUI_dir));
end

end