function ops = f_SLM_local_ops(ops)
% EXAMPLE of a rig's own settings file (C9, 12-01). To use it on a rig:
%   COPY this file to SLM_GUI\f_SLM_local_ops.m (the repo root, next to f_SLM_default_ops.m), i.e. remove
%   "_example" from the copy's name. Copy, don't rename: this example stays in git; the copy is git-ignored, so
%   pulls never overwrite it and it never goes to git. (The function inside is already named f_SLM_local_ops, as
%   the copy needs; the editor's "known by its file name" note on this example is expected.)
% Every line below is commented out = the copy changes nothing until you uncomment / edit what this rig needs.
% Keep only what differs on this rig; everything else keeps f_SLM_default_ops.m (and its future changes).
%
% Applied at the end of f_SLM_default_ops (f_sg_apply_local_ops), so the GUI and the calibration scripts all
% use it. Order: f_SLM_default_ops (repo) -> this file (rig) -> saved state (GUI additions only, loaded at start) -> live GUI edits.
% At startup the changes are printed ("Local ops (...): ..."). A typo stops with an error, never ignored.
%
% Written like f_SLM_default_ops:
%   ops.<name> = value;                                               one setting (replaced)
%   slm = struct();  slm.SLM_name = 'BNS1920';  slm.<field> = value;  ...
%   ops.SLM_params = f_sg_modify_entry(ops.SLM_params, 'SLM', slm);   MODIFY: only these fields of that SLM
%                                                                     (the rest, and later repo changes, kept); or add it
%   ops.SLM_params = f_sg_add_entry(ops.SLM_params, 'SLM', slm);      ADD the whole entry (replaces one of the same
%                                                                     name; missing fields from the template defaults)
%   ops.SLM_params = [];                                              clear a list (then add only this rig's entries)
% Types (list, name field): 'SLM' (SLM_params, SLM_name), 'objective' (objectives, obj_name),
% 'region' (region_list, reg_name), 'region_params' (region_params, SLM_name + obj_name + reg_name),
% 'pattern' (xyz_patterns, pat_name). Names ignore case.
% Moving calibration_dir / save_dir moves the folders under them (lut_dir, save_AO_dir, ...) unless set here too.

%% hardware on this rig
% ops.NI_DAQ_dvice = 'dev2';
% ops.NI_DAQ_counter_channel = 0;
% ops.NI_DAQ_AI_channel = 0;
% ops.NI_DAQ_AO_channel = 0;

%% SDK / ImageGen install on this PC
% ops.imageGen_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_1920_4_857';

%% SLMs: modify only the fields that differ here
% slm = struct();
% slm.SLM_name = 'BNS1920';
% slm.lut_fname = 'linear_cut_940_1064.lut';
% slm.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_1920_4_857';
% ops.SLM_params = f_sg_modify_entry(ops.SLM_params, 'SLM', slm);

% add new entry (replaces an SLM of the same name):
% slm = struct();
% slm.SLM_name = 'BNS1920';
% slm.is_OD = 0;  slm.SDK_ver = '4857';  slm.bit_depth = 12;  slm.height = 1152;  slm.width = 1920;
% slm.lut_fname = 'linear_cut_940_1064.lut';
% slm.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink_SDK_all\SDK_1920_4_857';
% slm.regions_use = {'Right half', 'Left half', 'Full SLM'};
% ops.SLM_params = [];       % clears the whole SLM list first (then only the SLMs added here exist on this rig)
% ops.SLM_params = f_sg_add_entry(ops.SLM_params, 'SLM', slm);

%% where data goes (the folders under save_dir / calibration_dir follow)
% ops.save_dir = 'E:\SLM_outputs';
% ops.AO_recording_dir = 'E:\data\SLM\AO';

%% region params on this rig (named by SLM + objective + region)
% rp = struct();
% rp.SLM_name = 'BNS1920';
% rp.obj_name = '25X_fat';
% rp.reg_name = 'Right half';
% rp.effective_NA = 0.5;
% ops.region_params = f_sg_modify_entry(ops.region_params, 'region_params', rp);

%% algorithm defaults
% ops.random_superposition_seed = 0;
% ops.GS_num_iterations = 100;
end
