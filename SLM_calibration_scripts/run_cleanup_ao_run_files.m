%% Remove recomputable Zernike stacks from saved AO runs (open this file and press Run)
% Empties ao_data.all_modes_phase and ao_data.ao_params.region_params.AO_wf.all_modes in
% zernike_scan_data_*.mat files and stores their mode lists instead (cleanup_ao_run_files.m).
% A file is only replaced after its stacks are rebuilt from the file's own params (within tol) and
% the rewritten file is checked field by field. Anything that doesn't pass is left untouched.
%
% 1) Run with dry_run = true  -> lists what would change and how much, writes nothing
% 2) Set dry_run = false, run again -> cleans; originals go to backup_all_modes\ next to each file
% 3) After checking a few cleaned files, delete the backup_all_modes\ folders to free the space
%    (or set keep_backup = false to have the originals deleted once the checks pass)

%% settings
dry_run = false;
keep_backup = true;
tol = 1e-10;        % rebuilt vs saved stack, max |diff|: 2023 files give ~1e-14 (rounding); 0 = bit-exact only

folders = {
    '\\BESTIA_SLM\Users\rylab_901c_slm\Desktop\Yuriy\SLM_GUI\SLM_outputs\AO_outputs'
    };

%% paths (f_sg_gen_zernike_modes etc.)
this_dir = fileparts(mfilename('fullpath'));
gui_dir = fileparts(this_dir);
addpath(genpath(fullfile(gui_dir, 'SLM_GUI_funcions')));
addpath(this_dir);

%% runwhat d
warn_state = warning('off', 'backtrace');
report = cleanup_ao_run_files(folders, dry_run, keep_backup, tol);
warning(warn_state);
