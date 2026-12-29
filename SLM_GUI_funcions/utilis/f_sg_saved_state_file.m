function fname = f_sg_saved_state_file(GUI_dir)
% The saved-state file (f_sg_state_save / f_sg_state_load, automatic since 12-29): <GUI_dir>\SLM_GUI_saved_state.mat (what was changed in the GUI; renamed 12-01
% from SLM_GUI_local_ops.mat, so the "ops" names stay for settings files: f_SLM_default_ops.m, f_SLM_local_ops.m).
% Only the old file there: it is renamed to the new name (same bytes, nothing left behind). Both there: the new
% one is used, the old one is ignored.

fname = fullfile(GUI_dir, 'SLM_GUI_saved_state.mat');
old = fullfile(GUI_dir, 'SLM_GUI_local_ops.mat');
if ~exist(fname, 'file') && exist(old, 'file')
    [ok, msg] = movefile(old, fname);
    if ~ok
        error('Saved state: could not rename %s to %s: %s', old, fname, msg);
    end
    fprintf('Saved state: renamed %s -> %s (file renamed 12-01)\n', old, fname);
end
end
