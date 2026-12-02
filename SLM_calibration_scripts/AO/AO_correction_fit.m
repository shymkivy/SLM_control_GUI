clear;
close all;

%%

fnames = {
          %'zernike_scan_data_5_10_23_15h_8m_z-250.mat';...
          % 'zernike_scan_data_5_10_23_23h_16m_z-250.mat';... % 7 order only
          'zernike_scan_data_5_17_23_1h_53m_z-250.mat';...
          %'zernike_scan_data_5_6_23_13h_45m_z-200.mat';...
          %'zernike_scan_data_5_11_23_22h_42m_z-200.mat';...
          'zernike_scan_data_5_17_23_16h_47m_z-200.mat';...
          %'zernike_scan_data_5_5_23_22h_40m_z-150.mat';...
          'zernike_scan_data_5_17_23_14h_10m_z-150.mat';...
          %'zernike_scan_data_4_22_23_20h_35m_z-100.mat';...
          %'zernike_scan_data_5_7_23_22h_49m_z-100.mat';...
          'zernike_scan_data_5_17_23_18h_48m_z-100.mat';...
          %'zernike_scan_data_4_23_23_18h_34m_z-50.mat';...
          'zernike_scan_data_5_17_23_20h_49m_z-50.mat';...
          'zernike_scan_data_5_9_23_20h_9m_z0.mat';...
          %'zernike_scan_data_4_23_23_2h_5m_z50.mat';...
          'zernike_scan_data_5_17_23_22h_32m_z50.mat';...
          %'zernike_scan_data_5_10_23_20h_16m_z100.mat';...
          'zernike_scan_data_5_18_23_0h_1m_z100.mat';...
          %'zernike_scan_data_5_8_23_15h_49m_z150.mat';...
          'zernike_scan_data_5_11_23_18h_30m_z150.mat'...
          %'zernike_scan_data_5_9_23_15h_25m_z200.mat';...
          %'zernike_scan_data_5_11_23_17h_47m_z200.mat';...
          %'zernike_scan_data_5_13_23_1h_34m_z200.mat';...
          'zernike_scan_data_5_18_23_22h_11m_z200.mat';...
          %'zernike_scan_data_5_10_23_13h_44m_z250.mat';...
          %'zernike_scan_data_5_10_23_19h_15m_z250.mat';... % 7 order only
          %'zernike_scan_data_5_11_23_16h_5m_z250.mat';...
          %'zernike_scan_data_5_12_23_18h_27m_z250.mat';...
          %'zernike_scan_data_5_13_23_16h_50m_z250.mat';...
          'zernike_scan_data_5_13_23_18h_21m_z250.mat';...
          };

gui_path = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_GUI\';
addpath(genpath([gui_path '\SLM_GUI_funcions']));
%addpath(genpath([gui_path '\SLM_calibration_scripts']));
 

init_ao_file = 'AO_correction_25x_maitai_4_16_23.mat';
      
fpath = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_outputs\AO_outputs\4_22_23\';

save_fname = 'AO_correction_25x_maitai_5_19_23';



% fnames = {'zernike_scan_data_4_16_23_22h_59m_z-50.mat';...
%           'zernike_scan_data_4_16_23_23h_45m_z50.mat'};
%       
% fpath = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_outputs\AO_outputs\4_16_23\';
% 
% save_fname = 'AO_correction_25x_maitai_4_16_23';


% fnames = {'zernike_scan_data_fianium_11_25_21_18h_53m';...
%           'zernike_scan_data_fianium_11_25_21_19h_31m.mat';...
%           'zernike_scan_data_fianium_11_25_21_20h_47m.mat';...
%           'zernike_scan_data_fianium_11_25_21_23h_40m.mat';...
%           %'zernike_scan_data_fianium_11_25_21_15h_6m.mat';...
%           %'zernike_scan_data_11_22_21_17h_22m.mat';...
%           'zernike_scan_data_fianium_11_25_21_22h_15m.mat'};
%       
% fpath = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_outputs\AO_outputs\11_25_21\';
% 
% save_fname = 'AO_correction_25x_fianium_11_21_21_test';

% % no z
% fnames = {'zernike_scan_data_11_21_21_14h_59m.mat';...
%           'zernike_scan_data_11_21_21_15h_40m.mat';...
%           'zernike_scan_data_11_21_21_17h_12m.mat';...
%           'zernike_scan_data_11_21_21_18h_7m.mat';...
%           'zernike_scan_data_11_21_21_19h_10m.mat'};
%       
% fpath = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_outputs\AO_outputs\11_21_21\';
% 
% save_fname = 'AO_correction_25x_maitai_11_21_21_test';


% fpath = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_outputs\AO_outputs\12_12_20';
% 
% fnames = {'zernike_scan_data_20x_0um_25step_12_20_20_19h_10m';...
%           'zernike_scan_data_20x_60um_25step_12_20_20_16h_53m';...
%           'zernike_scan_data_20x_-60um_25step_12_20_20_18h_27m';...
%           'zernike_scan_data_20x_120um_25step_12_20_20_16h_6m';...
%           'zernike_scan_data_20x_-120um_25step_12_20_20_17h_41m'};
% 
% save_fname = 'AO_correction_20x_maitai_12_20_20_test';

%%
modes_to_fit = 1:50;     % 1-based mode index, as in AO files (= OSA + 1; the GUI "modes to fit" field takes OSA)


fit_type = 'linearinterp'; % 'poly1_constrain_z0' 'poly1', 'poly2', 'spline', 'smoothingspline', linearinterp
spline_smoothing_param = 0.5;

constrain_z0 = 0;
ignore_zeros = 0;

save_mode_data = 0;

extra_plots = 0;

z_defocus_correct_thresh = 140;

%%
ao_init_corr_weights = [1 0];
if exist('init_ao_file', 'var')
    if ~isempty(init_ao_file)
        ao_init_data = load([fpath '\' init_ao_file]);
        ao_init_corr_weights = ao_init_data.AO_correction.fit_weights;
    end
end

%z_depths = [-100; 100; 0; 50; -50];

num_fnames = numel(fnames);
  
AO_data = struct;
has_mode_data = false(num_fnames,1);
mode_data_all = cell(num_fnames,1);
max_modes = 1;
use_run = true(num_fnames, 1);
for n_corr = 1:num_fnames
    data = load([fpath '\' fnames{n_corr}]);
    if isfield(data, 'ao_data')
        data = data.ao_data;
    end
    if ~isfield(data, 'AO_correction') || isempty(data.AO_correction)
        fprintf('%s: no AO iterations in this run, not used\n', fnames{n_corr});
        use_run(n_corr) = false;
        continue
    end
    if isfield(data, 'ao_params')
        ao_params = data.ao_params;
        AO_data(n_corr).ao_params = ao_params;
        if isfield(ao_params, 'coord')
            AO_data(n_corr).Z = ao_params.coord.xyzp(3)*1e6;
            if abs(AO_data(n_corr).Z) > 500
                AO_data(n_corr).Z = AO_data(n_corr).Z/10;
            end
        else
            AO_data(n_corr).Z = ao_params.init_coord.xyzp(3);
        end
        if isfield(AO_data(n_corr).ao_params, 'mode_data_all')
            has_mode_data(n_corr) = 1;
            mode_data_all(n_corr) = AO_data(n_corr).ao_params.mode_data_all;
            if ~save_mode_data
                AO_data(n_corr).ao_params = rmfield(AO_data(n_corr).ao_params, 'mode_data_all');
            end
        end
        if isfield(AO_data(n_corr).ao_params, 'deets_pre')
            AO_data(n_corr).ao_params = rmfield(AO_data(n_corr).ao_params, 'deets_pre');
        end
        if isfield(AO_data(n_corr).ao_params, 'region_params')
            AO_data(n_corr).ao_params = rmfield(AO_data(n_corr).ao_params, 'region_params');
        end
    end
    if isfield(data, 'init_AO_correction')
        AO_init = data.init_AO_correction;
        AO_init(AO_init(:,2) == 0,:) = [];
    else    % very old runs without init_AO_correction: weight*z, right only for a poly1_constrain_z0 init_ao_file
        AO_init = ao_init_corr_weights .* [1, AO_data(n_corr).Z];
    end
    % defocus compensation = last refocused z - target z; NaN (left out of that fit only,
    % f_sg_AO_do_zernike_fit) when the run has no refocus (Refocus dist 0 / num steps 1)
    if isfield(data, 'ao_params') && isfield(data.ao_params, 'refocus') && ~data.ao_params.refocus
        defocus_eff = NaN;
    elseif isfield(data, 'z_all')
        if isfield(data, 'z_all_idx')
            defocus1 = data.z_all(logical(data.z_all_idx));
        else
            idx1 = data.z_all~=0;
            if sum(idx1)
                defocus1 = data.z_all(idx1);
            else
                defocus1 = data.z_all;
            end
        end
        if isempty(defocus1)
            defocus_eff = NaN;
        else
            defocus_eff = defocus1(end);
        end
    else
        defocus_eff = AO_data(n_corr).Z;
    end
    if isnan(defocus_eff)
        fprintf('%s: no refocus data, left out of the defocus compensation fit\n', fnames{n_corr});
    end
    correction1 = [{AO_init}; data.AO_correction];
    correction2 = cat(1,correction1{:});
    max_modes2 = max(correction2(:,1));
    correction3 = zeros(max_modes2, 2);
    has_data = false(max_modes2,1);
    for n_mode = 1:max_modes2
        idx1 = correction2(:,1) == n_mode;
        correction3(n_mode, 1) = n_mode;
        if sum(idx1)
            correction3(n_mode, 2) = sum(correction2(idx1,2));
            has_data(n_mode) = 1;
        end
    end
    max_modes = max(max_modes, max_modes2);
    AO_data(n_corr).AO_correction = correction3(has_data,:);
    AO_data(n_corr).defocus_comp = defocus_eff - AO_data(n_corr).Z;
end
AO_data = AO_data(use_run);

%z_all = [AO_data.Z]';

%%
if extra_plots
    mode_data1 = mode_data_all{3}{1};

    mode_data2 = mode_data1([mode_data1.mode] == 4);

    uq_1 = unique([mode_data2.weight]);

    % uq_2 = uq_1(1:3);
    % 
    % figure;
    % for n_w = 1:numel(uq_2)
    %     mode_data3 = mode_data2([mode_data2.weight] == uq_2(n_w));
    %     for n_im = 1:3
    %         num_sp = (n_w-1)*3+n_im;
    %         idx = [mode_data3.num_repeat] == n_im;
    %         subplot(numel(uq_2),3,num_sp)
    %         imagesc(mode_data3(idx).im_sm2)
    %         title(['rep ' num2str(n_im)])
    %         if n_im == 1
    %             ylabel(sprintf('w=%.2f', uq_2(n_w)))
    %         end
    %     end
    % end


    uq_2 = uq_1;

    f1 = figure;
    clim1 = [0 0];
    for n_w = 1:numel(uq_2)
        mode_data3 = mode_data2([mode_data2.weight] == uq_2(n_w));
        for n_im = 1:3
            num_sp = (n_im-1)*numel(uq_2)+n_w;
            idx = [mode_data3.num_repeat] == n_im;
            subplot(3, numel(uq_2) ,num_sp)
            if isfield(mode_data3, 'im_sm2'); im_show = mode_data3(idx).im_sm2; else; im_show = mode_data3(idx).im_sm; end   % runs from 11-07 save im_sm only
            im1 = imagesc(im_show);
            clim1(1) = min([im1.Parent.CLim(1) clim1(1)]);
            clim1(2) = max([im1.Parent.CLim(2) clim1(2)]);
            title(sprintf('w=%.2f', uq_2(n_w)))
            if n_w == 1
                ylabel(['rep ' num2str(n_im)])
            end
        end
    end
    for n_pl = 1:numel(f1.Children)
        f1.Children(n_pl).CLim = clim1;
    end

    intens_raw = zeros(numel(uq_2),3);
    intens_sm = zeros(numel(uq_2),3);
    intens_raw2 = zeros(numel(uq_2),3);
    for n_w = 1:numel(uq_2)
        mode_data3 = mode_data2([mode_data2.weight] == uq_2(n_w));
        for n_im = 1:3
            idx = [mode_data3.num_repeat] == n_im;

            intens_raw(n_w, n_im) = mode_data3(idx).intensity_raw;
            intens_sm(n_w, n_im) = mode_data3(idx).intensity_sm;

            figure;  hold on;
            imagesc(mode_data3(idx).im_sm)

            plot(mode_data3(idx).cent_mn(2), mode_data3(idx).cent_mn(1), 'ro')

        end
    end

    col1 = parula(3);
    figure; hold on;
    for n_pl = 1:3
        plot(uq_2, intens_raw(:,n_pl), 'color', col1(n_pl,:))
        plot(uq_2, intens_sm(:,n_pl), 'Linewidth', 2, 'color', col1(n_pl,:))
    end
    plot(uq_2,mean(intens_raw,2), 'r')

end

%%

fit_params.ignore_sherical = 1;
fit_params.fit_type = fit_type;
fit_params.spline_smoothing_param = spline_smoothing_param;
fit_params.constrain_z0 = constrain_z0;
fit_params.ignore_zeros = ignore_zeros;
fit_params.plot_corr = 1;
fit_params.plot_extra = 1;
fit_params.z_defocus_correct_thresh = z_defocus_correct_thresh;
AO_correction = f_sg_AO_do_zernike_fit(AO_data, modes_to_fit, fit_params);
% the settings of this fit, so a refit (f_sg_AO_compute_wf without the toolbox, the Python GUI)
% gives the same result instead of using the GUI's settings
AO_correction.fit_params = fit_params;
AO_correction.modes_to_fit = modes_to_fit;
% no cfit objects in the file: MATLAB and Python refit from AO_data + fit_params on every load
AO_correction = rmfield(AO_correction, intersect(fieldnames(AO_correction), {'fit_fx', 'fit_defocus_comp'}));


%%
save_fpath = [fpath save_fname '.mat'];
if exist(save_fpath, 'file')            % an earlier AO correction (maybe in use): ask before replacing it
    old_corr = load(save_fpath, 'AO_correction');
    if isfield(old_corr, 'AO_correction') && isequaln(old_corr.AO_correction, AO_correction)
        fprintf('%s already holds this AO correction: not rewritten\n', save_fpath);
        return
    end
    if ~strcmpi(input(sprintf('%s exists (a different AO correction). Overwrite? [y]: ', save_fpath), 's'), 'y')
        error('Not saved: %s exists (change save_fname to write a new file)', save_fpath);
    end
end
save(save_fpath, 'AO_correction');
fprintf('Saved %s\n', save_fpath);
