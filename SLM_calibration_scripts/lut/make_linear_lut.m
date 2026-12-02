clear;
close all;

addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'calibration_functions'));      % f_SLM_write_lut
% (the old 'load stuff for testing' read linear2.lut, which doesn't exist, and was overwritten below anyway)
% NOTE: fname_save below is the 1920's global LUT in use: writing it replaces that file

%% generate smaller linear lut version for higher sampling of voltage values
% bns linear lut is 11 bit not 12? (0-2047)

fname_save = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_calibration\lut_calibration\linear_cut_940_1064.lut';

n_vals = 256;

lut_min = 500; % 940 min
lut_max = 1650; % 1064 max

lut_array = zeros(n_vals,2);

lut_array(:,1) = 0:(n_vals-1);
lut_array(:,2) = round(linspace(lut_min, lut_max, n_vals));


if exist(fname_save, 'file')        % the default name is the 1920's LUT in use: ask before replacing it
    old_lut = f_SLM_read_lut(fname_save);
    if isequal(old_lut, lut_array)
        fprintf('%s already holds this LUT: not rewritten\n', fname_save);
        return
    end
    if ~strcmpi(input(sprintf('%s exists (a different LUT). Overwrite? [y]: ', fname_save), 's'), 'y')
        error('Not saved: %s exists (change fname_save to write a new file)', fname_save);
    end
end
f_SLM_write_lut(lut_array, fname_save)
fprintf('Saved %s\n', fname_save);


% data = load(path1);
% figure; plot(data(:,2))
% 
% 
% save('temp.lut', 'data')