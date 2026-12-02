%% Script for getting data for calibration lut
% can either use TDLC and grab frames or wait for trigger with some other method
% start by running the global calibration
% if need regional, use previos global for blaze deflect blank
% for better calibration, especially regional better to use photodiode and
% first order, not zero

% lut pipeline step 1/3

%%
if exist('ops', 'var')
    if isfield(ops, 'sdkObj')
        ops.sdkObj.close();
    end
    if isfield(ops, 'igObj')
        ops.igObj.close();
    end
end

if exist('cam_out', 'var')
    if isfield(cam_out, 'hdl_cam')
        TLDC_set_Cam_Close(cam_out.hdl_cam);   
    end
end

clear;

%%
gui_dir = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_GUI';
addpath(gui_dir);
addpath(genpath(gui_dir));

ops = f_SLM_default_ops(gui_dir);

% enter correction to use here
ops.lut_correction_fname = 'photodiode_lut_940_slm5221_4_7_22_right_half_corr2_sub_region_interp_corr';
%ops.lut_correction_fname = 'photodiode_lut_940_slm5221_4_7_22_right_half_corr2_sub_region_interp_corr.mat';
%ops.lut_correction_fname = 'photodiode_lut_1064_slm5221_4_7_22_left_half_corr2_sub_region_interp_corr.mat';

%%
ops.SLM_type = 'BNS1920'; % 'BNS1920', 'BNS512', 'BNS512OD' Which SLM name from default params to use

SLM_params = ops.SLM_params(strcmpi({ops.SLM_params.SLM_name}, ops.SLM_type));
ops.SLM_params_use = SLM_params;

% if strcmpi(ops.SLM_type, 'BNS1920')
%     %ops.lut_fname =  'linear.lut'; %'photodiode_lut_comb_1064L_940R_64r_11_12_20_from_linear.txt';
%     %ops.lut_fname =  'photodiode_lut_comb_1064L_940R_64r_11_12_20_from_linear.txt';
%     %ops.lut_fname =  'photodiode_lut_940_1r_11_10_20_14h_37m_from_linear.lut';
%     ops.lut_fname = 'linear_cut_940_1064.lut'; %'linear_cut_940_1064.lut';
%     %ops.lut_fname = 'photodiode_lut_comb_1064L_940R_64r_11_12_20_from_linear.txt'; %;linear.lut
%     %ops.lut_fname = 'slm5221_at940_fo_1r_11_5_20.lut'; %'linear.lut';
%     %ops.lut_fname = 'slm5221_at1064_fo_1r_11_5_20.lut'; %'linear.lut';
% elseif strcmpi(ops.SLM_type, 'BNS512')
%     % Prairie 1, sdk with no overdrive. Will not accept initial regional lut
%     ops.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink\SDK';
%     ops.lut_fname =  'linear.lut';
% elseif strcmpi(ops.SLM_type, 'BNS512OD')  % overdrive SLM needs to be initialized with regional lut
%     % 901D, with overdrive, requires initial regional lut (init_lut_fname)
%     ops.SLM_SDK_dir = 'C:\Program Files\Meadowlark Optics\Blink OverDrive Plus\SDK';
%     ops.init_lut_fname =  'SLM_3329_20150303.txt'; % SLM_3329_20150303.txt; slm4317_test_regional.txt
% end


%% Parameters
ops.use_TLDC = 0;           % Thorlabs DCx camera (SLM_GUI\libraries\TLDC_MEX + Thorlabs driver); analysis: s2 -> s23
ops.use_photodiode = 1;
photodiode_ai = 1;          % DAQ analog input of the photodiode (ai1); the device is ops.NI_DAQ_dvice (rig file)
ops.plot_phase = 1;

ops.NumGray = 256;          % bit depth

% to use meadolwark analysis need 8x8, to use their mask need equal m and n
ops.num_regions_m = 1;% 4 8;
ops.num_regions_n = 2;% 8 16;

%16R 940nm p120
ops.PixelsPerStripe = 8;	
ops.horizontalStripe = 0;

ops.DAQ_num_sessions = 200;

%%

slm_roi = 'left_half'; % 'full' 'left_half'(1064) 'right_half'(940)

save_pref = '1064_check_Fianium_maitai_corr2';
%save_pref = '1064_Fianium_maitai_corr2';
%save_pref = '1064_slm5221_fianium';

ops.NumRegions = ops.num_regions_m  * ops.num_regions_n;

%% add paths and create save name
ops.time_stamp = sprintf('%s_%sh_%sm',datetime('now','Format','y_M_d'),datetime('now','Format','HH'),datetime('now','Format','mm'));    % datetime: mm = minutes, MM = month
ops.save_file_name = sprintf('lut_%s_%dr_%s.mat', save_pref,ops.NumRegions, ops.time_stamp);
if ~exist(ops.save_lut_dir, 'dir')
    mkdir(ops.save_lut_dir);
end

%%
regions_run = f_lut_get_regions_run2(slm_roi, ops.num_regions_m, ops.num_regions_n);
regions_run = sort(regions_run(:));

%% the prior LUT correction must be from the side this run measures (s23 combines them per side); checked before the SLM starts
if ~isempty(ops.lut_correction_fname)
    prior_load = load([ops.lut_dir '\' SLM_params.lut_fname(1:end-4) '_correction\' ops.lut_correction_fname], 'lut_corr');
    prior_side = f_lut_corr_side(prior_load.lut_corr, ops.lut_correction_fname);
    f_lut_prior_lut_note(prior_load.lut_corr, SLM_params.lut_fname, ops.lut_correction_fname);
    if isempty(prior_side)
        error('Prior correction %s: its SLM side is unknown (no saved slm_roi, no left_half/right_half/full_slm in the name)', ops.lut_correction_fname);
    end
    if ~strcmpi(prior_side, slm_roi)
        error('Prior correction %s was measured on %s, this run measures %s (slm_roi): use a prior from the same side, or none', ...
            ops.lut_correction_fname, prior_side, slm_roi);
    end
end

%% Initialize SLM
ops = f_SLM_initialize(ops);
ops = f_imageGen_load(ops);
ops.igObj.init(ops.sdkObj.height, ops.sdkObj.width);
ops.guiObj = GUIobj(ops.sdkObj);

%% load lut correction data
lut_data = [];

if ~isempty(ops.lut_correction_fname)
    width = ops.sdkObj.width;
    height = ops.sdkObj.height;
    lut_corr_path = [ops.lut_dir '\' SLM_params.lut_fname(1:end-4) '_correction\' ops.lut_correction_fname];
    lut_load = load(lut_corr_path);    
    lut_data2(1).lut_corr = lut_load.lut_corr.lut_corr;
    
    region_idx = f_gen_region_index_mask(height, width, ops.num_regions_m, ops.num_regions_n);
    
    n_idx = ones(width, 1);
    n_px = ceil((1:width)'/width*ops.num_regions_n);
    if strcmpi(slm_roi, 'right_half')
        n_idx(n_px <= floor(ops.num_regions_n/2)) = 0;
    elseif strcmpi(slm_roi, 'left_half')
        n_idx(n_px > floor(ops.num_regions_n/2)) = 0;
    end
    
    lut_data2(1).m_idx = ones(height, 1);
    lut_data2(1).n_idx = n_idx;
    lut_data = [lut_data; lut_data2];
end

ops.lut_data = lut_data;
ops.slm_roi = slm_roi;
ops.regions_run = regions_run;

%%
cont1 = input('Turn laser on and reply [y] to continue:', 's');

%%
if ops.use_TLDC
    if exist('cam_out', 'var')
        if isfield(cam_out, 'hdl_cam')
            TLDC_set_Cam_Close(cam_out.hdl_cam);   
        end
    end
    [cam_out, ops.cam_params] = f_TLDC_initialize(ops);
end

if ops.use_photodiode
    % Setup counter
    session = daq('ni');
%     session.addCounterInputChannel('dev2', 'ctr0', 'EdgeCount');
%     resetCounters(session);
    
    % last time differential setting worked well, with diff switch on on
    % the daq as well. single ended on both stopped working for some reason
    session.addinput(ops.NI_DAQ_dvice, sprintf('ai%d', photodiode_ai), 'Voltage');   % was 'dev2', 'ai1' hard-coded
    % make the data acquisition 'SingleEnded, to separate the '
%     for nchan = 1:length(session.Channels)
%         if strcmpi(session.Channels(nchan).ID(1:2), 'ai')
%             session.Channels(nchan).TerminalConfig = 'SingleEnded';
%             session.Channels(nchan).Range = [-10 10];
%         end
%     end
    ops.DAQ_rate = 1000;
    session.Rate = ops.DAQ_rate;
    %session.NumberOfScans = ops.DAQ_num_sessions;
end


%% create gratings and upload
if ops.sdkObj.SDK_created == 1 && strcmpi(cont1, 'y')
    region_gray = zeros(ops.NumGray*numel(regions_run),2);
    
    SLM_blank = ops.guiObj.generateBlankP();     % a pointer: a plain matrix fails in f_SLM_update once a WFC is set
    f_SLM_update(ops, SLM_blank);
    
    SLM_mask = ops.guiObj.init_pointer();
    
    %% generate SLM image
    stripes = ops.guiObj.generateStripes(0,1,ops.PixelsPerStripe, ops.horizontalStripe);
    region_idx = ops.guiObj.generateRegionIndexMask(ops.num_regions_m, ops.num_regions_n);

    % stripes = f_gen_stripes(ops.sdkObj.height, ops.sdkObj.width, ops.PixelsPerStripe, ops.horizontalStripe);
    % region_idx = f_gen_region_index_mask(ops.sdkObj.height, ops.sdkObj.width, ops.num_regions_m, ops.num_regions_n);
    %ops.region_idx = region_idx;
    %%
    if ops.plot_phase
        SLM_fig = figure;
        SLM_im = imagesc(reshape(SLM_mask.Value, ops.sdkObj.width, ops.sdkObj.height)'); axis equal tight;
        clim([0 255]);
        SLM_fig.Children.Title.String = 'SLM phase';
    end
    
    if ops.use_TLDC
        % one region's frames in memory (~335 MB at full sensor); each region is written to the run file
        % when done (all regions at once was 335 MB x regions, e.g. 21 GB for 64). s2 reads it region by region
        cam_file = [ops.save_lut_dir '\TDLC_' ops.save_file_name];
        reg_frames = zeros(size(cam_out.cam_frame,1), size(cam_out.cam_frame,2), ops.NumGray, 'uint8');
        cam_fig = figure;
        cam_im = imagesc(cam_out.cam_frame'); axis equal tight;
        %caxis([1 256]);
        cam_fig.Children.Title.String = 'Camera';
    end
    
    if ops.use_photodiode
        AI_intensity = zeros(ops.NumGray*numel(regions_run), 1);
        phd_fig = figure;
        x1 = ones(ops.NumGray, numel(regions_run))*255;
        y1 = zeros(ops.NumGray, numel(regions_run));
        phd_plot = plot(x1,y1); axis tight;
        %caxis([1 256]);
        phd_fig.Children.Title.String = 'Photodiode';

        % wait 30 sec to let voltage stabilize
        tic;
        while toc<30
            data = read(session,ops.DAQ_num_sessions,"OutputFormat","Matrix");
            pause(0.01)
        end
    end
    
    %loop through each region
    for n_reg = 1:numel(regions_run)
        for Gray = 0:(ops.NumGray-1)
            Region = regions_run(n_reg);
            idx1 = (n_reg-1)*ops.NumGray+Gray + 1;
            
            region_gray(idx1,:) = [Region, Gray];
            
            
            region_mask = ops.guiObj.generateBlank();
            region_mask(region_idx == Region) = 1;
            region_mask = flipud(region_mask);
            holo_image = stripes.*region_mask*Gray;

            % holo_image is upside-down vs the GUI (the rot90 upload below flips it back), so the
            % prior correction is applied in GUI orientation, as the GUI and s23 place it
            holo_image_corr = flipud(f_apply_lut_corr(flipud(holo_image), lut_data, 0));
            SLM_mask.Value = reshape(rot90(uint8(holo_image_corr), 3),[],1);

            %Generate the stripe pattern and mask out current region
            %calllib('ImageGen', 'Generate_Stripe', SLM_blank, ops.width, ops.height, ops.PixelValue, Gray, ops.PixelsPerStripe);
            %calllib('ImageGen', 'Mask_Image', SLM_blank, ops.width, ops.height, Region, ops.NumRegions); % 
            
            % update mask
            %calllib('ImageGen', 'Generate_Solid', SLM_mask, ops.width, ops.height, 1);
            %calllib('ImageGen', 'Mask_Image', SLM_mask, ops.width, ops.height, Region, ops.NumRegions); % 
            
            if ops.use_photodiode
                f_SLM_update(ops, SLM_mask);
                pause(0.01); %let the SLM settle for 10 ms
                % scan intensity
                %data = startForeground(session);
                data = read(session,ops.DAQ_num_sessions,"OutputFormat","Matrix");
                AI_intensity(idx1) = mean(data);
                phd_plot(n_reg).XData(Gray+1) = region_gray(idx1,2); 
                phd_plot(n_reg).YData(Gray+1) = AI_intensity(idx1);
                phd_fig.Children.Title.String = sprintf('Gray %d/%d; Region %d/%d', Gray+1,ops.NumGray,Region+1,ops.NumRegions);
            end
            
            if ops.use_TLDC   % Thorlabs camera
                f_SLM_update(ops, SLM_mask);
                pause(0.01); %let the SLM settle for 10 ms
                TLDC_get_Cam_Im(cam_out.hdl_cam);
                cam_im.CData = cam_out.cam_frame';
                reg_frames(:,:,Gray+1) = cam_out.cam_frame;
                cam_fig.Children.Title.String = sprintf('Gray %d/%d; Region %d/%d', Gray+1,ops.NumGray,Region+1,ops.NumRegions);
                pause(.02);
            end
            
            if ops.plot_phase
                SLM_im.CData = reshape(SLM_mask.Value, ops.sdkObj.width, ops.sdkObj.height)';
                SLM_fig.Children(end).Title.String = sprintf('Gray %d/%d; Region %d/%d', Gray+1,ops.NumGray,Region+1,ops.NumRegions);
                drawnow;
                %figure; imagesc(reshape(SLM_image.Value, ops.width, ops.height)')
            end
        end
        if ops.use_TLDC     % this region to the run file (frames (n_reg-1)*NumGray + 1..NumGray), buffer reused
            if n_reg == 1
                cam_mf = matfile(cam_file, 'Writable', true);       % new file = v7.3, partial writes
                cam_mf.calib_im_series = reg_frames;
            else
                cam_mf.calib_im_series(:, :, (n_reg-1)*ops.NumGray + (1:ops.NumGray)) = reg_frames;
            end
        end
    end
    f_SLM_update(ops, SLM_blank);

    % saved ops without the SDK / ImageGen / GUI objects (their C pointers make the file warn on load, M2);
    % s23 reads the SLM from ops.SLM_params_use
    ops_obj = ops;
    ops = rmfield(ops, intersect(fieldnames(ops), {'sdkObj', 'igObj', 'guiObj'}));
    if ops_obj.use_photodiode
        save([ops.save_lut_dir '\photodiode_' ops.save_file_name], 'region_gray', 'AI_intensity', 'ops', '-v7.3');
        new_dir1 = [ops.save_lut_dir '\photodiode_' ops.save_file_name(1:end-4)];
        % dump the AI measurements to a csv file
        mkdir(new_dir1);
        for n_reg = 1:numel(regions_run)
            Region = regions_run(n_reg);
            r_idx = region_gray(:,1) == Region;
            filename = ['Raw' num2str(Region) '.csv'];
            csvwrite([new_dir1 '\' filename], [region_gray(r_idx,2), AI_intensity(r_idx)]);  
        end
    end
    if ops.use_TLDC
        save(cam_file, 'region_gray', 'ops', '-append');     % calib_im_series is already in it, written per region
    end
    ops = ops_obj;                               % the objects again, to close the SLM below
else
    disp('Not running anything...')
end

%% close SLM

cont1 = input('Done, turn off laser and press [y] close SLM:', 's');

f_SLM_close(ops);
ops.igObj.close();
if ops.use_TLDC
    TLDC_set_Cam_Close(cam_out.hdl_cam);            
end

