%% demo_noGUI_test: drive an SLM from a script, without the GUI
% Uses the same calls as the GUI: ops (repo defaults + this rig's f_SLM_local_ops.m) -> SDK by SDK_ver ->
% ImageGen patterns -> write. Run it all, or section by section (Ctrl+Enter).
% With no SLM attached, SDK 4857 (BNS1920) runs in simulation mode ("...running in simulation mode"), so it
% also works on a PC without hardware; SDK 4851 (BNS512 / BNS512OD) has no simulation and stops with an error.

gui_dir = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_GUI';     % the SLM_GUI folder on this PC
SLM_name = 'BNS1920';           % an SLM_name in ops.SLM_params: 'BNS1920', 'BNS512OD', 'BNS512', ...
write_pause = 1;                % s each test pattern stays on the SLM

if ~exist(fullfile(gui_dir, 'f_SLM_default_ops.m'), 'file')
    error('gui_dir is not the SLM_GUI folder: %s', gui_dir);
end
addpath(gui_dir);
addpath(genpath(fullfile(gui_dir, 'SLM_GUI_funcions')));

%% ops: the SLM in use (as f_sg_select_slm does in the GUI)
ops = f_SLM_default_ops(gui_dir);
idx = strcmpi({ops.SLM_params.SLM_name}, SLM_name);
if ~any(idx)
    error('SLM ''%s'' is not in SLM_params (%s)', SLM_name, strjoin({ops.SLM_params.SLM_name}, ', '));
end
ops.SLM_type = ops.SLM_params(find(idx, 1)).SLM_name;
ops.SLM_params_use = ops.SLM_params(find(idx, 1));

utilObj = UtilObj(ops);
utilObj.init_dir();             % creates the calibration folders if missing

%% SLM: SDK picked by SLM_params SDK_ver (sdk4857 / sdk4851), LUT loaded
ops = f_SLM_initialize(ops);
if ~ops.sdkObj.SDK_created
    error('SLM SDK %s was not created (see the messages above)', ops.SLM_params_use.SDK_ver);
end
% WFC (SLM_params WFC_fname, if set): added to every pattern on write (f_SLM_update -> add_WFC)
ops.sdkObj.WFC_im = f_sg_load_wfc(ops);

%% ImageGen: test patterns (gray levels 0-255, pixel buffer row-major H x W)
ops = f_imageGen_load(ops);
ops.igObj.init(ops.sdkObj.height, ops.sdkObj.width);
guiObj = GUIobj(ops.sdkObj);    % pointer <-> image (rad) helpers

pats = struct('name', {}, 'p', {});
pats(end+1) = struct('name', 'blank',             'p', guiObj.generateBlankP());
pats(end+1) = struct('name', 'stripe 0/128, 20px', 'p', ops.igObj.generateStripe(0, 128, 20, 0));
pats(end+1) = struct('name', 'checker 0/128, 20px','p', ops.igObj.generateCheckerboard(0, 128, 20));
pats(end+1) = struct('name', 'solid 128',          'p', ops.igObj.generateSolid(128));
pats(end+1) = struct('name', 'random',             'p', ops.igObj.generateRandom());

figure('Name', sprintf('demo_noGUI_test: %s patterns (phase 0-2pi)', ops.SLM_type));
for k = 1:numel(pats)
    subplot(1, numel(pats), k);
    imagesc(guiObj.pointer_to_im(pats(k).p), [0 2*pi]);
    axis image off;
    title(pats(k).name);
end

%% write each pattern to the SLM, end on blank
for k = [2:numel(pats) 1]
    fprintf('Writing %s\n', pats(k).name);
    f_SLM_update(ops, pats(k).p);
    pause(write_pause);
end

%% close: SDK (Delete_SDK, OverDrive powered off) and ImageGen
ops = f_SLM_close(ops);
ops.igObj.close();
disp('demo_noGUI_test done');
