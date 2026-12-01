%% Fix .mat files that contain C library pointers (open this file and press Run)
% Files that warn on load ("C library object not loaded", "Object could not be
% loaded") are re-saved without the pointers. Each original is copied first to a
% backup_pointers\ subfolder next to it. Clean files are not touched.
%
% 1) Run once with dry_run = true  -> lists what would change, writes nothing
% 2) Set dry_run = false and run again -> fixes the listed files
% Backup folders are skipped; already-clean files are only read, not touched.

%% settings
dry_run = true;

folders = {
    % 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_calibration'     % this PC: done 11-03
    'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_outputs'                                % this PC, ~39 GB: slow
    '\\BESTIA_SLM\Users\rylab_901c_slm\Desktop\Yuriy\SLM_GUI\SLM_calibration'          % rig
    '\\BESTIA_SLM\Users\rylab_901c_slm\Desktop\Yuriy\SLM_GUI\SLM_outputs'             % rig, over the network: slowest
    };

% files that crash MATLAB on load (damaged): full paths. If MATLAB crashes, the last line of the
% progress log (path printed at the start) is the file; add it here and run again.
skip = {
    };

%% paths (GUI classes must be on the path so saved SDK/ImageGen objects can be rebuilt)
this_dir = fileparts(mfilename('fullpath'));
gui_dir = fileparts(fileparts(this_dir));       % this file is in SLM_calibration_scripts\tools
addpath(genpath(fullfile(gui_dir, 'SLM_GUI_funcions')));
addpath(this_dir);

%% run
warn_state = warning('off', 'backtrace');      % shorter warning lines
report = fix_mat_pointers(folders, dry_run, skip);
warning(warn_state);

%% files that need attention
needs = report(~strcmp({report.status}, 'clean'));
if isempty(needs)
    disp('All files clean.');
else
    fprintf('\nFiles not clean:\n');
    for n = 1:numel(needs)
        fprintf('  %-12s %s\n', needs(n).status, needs(n).file);
    end
end
