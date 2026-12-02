%%
% lut pipeline step 2/3 (camera): frames -> zero / first order spot intensity per gray level ->
% <save_fname>\zero_ord\raw<Region>.csv and \first_ord\raw<Region>.csv ([gray, intensity]),
% the inputs of SLM_lut_s3_from_tcam.m and of Meadowlark's LUT generation software

clear;close all;

load_path = 'E:\data\SLM\lut_calibration\';
save_path = 'E:\data\SLM\lut_calibration\';

save_fname = 'lut_940_slm5221_maitai_1r_11_09_20_lutfname_1064_11_5_20';

% s1 camera runs (TDLC_*.mat) hold both calib_im_series and region_gray: use that file for both names
im_stack_fname = 'lut_images_940_slm5221_maitai_1r_11_09_20_12h_24m.mat';
region_gray_fname = 'lut_940_slm5221_maitai_1r_11_09_20_12h_24m.mat';

z_thresh = .6;
plot_stuff = 1;
spot_margin = 75;       % px around each spot that f_lut_get_mean_intensity reads (its ds)

%%
% frames read one region at a time (matfile), not the whole stack (~335 MB per region at full sensor)
load([load_path region_gray_fname], 'region_gray');
cam_mf = matfile([load_path im_stack_fname]);
frame_offset = size(cam_mf, 'calib_im_series', 3) - size(region_gray,1);   % old files: 1 extra first frame (was dropped)
if ~ismember(frame_offset, [0 1])
    error('%s has %d frames for %d region_gray rows', im_stack_fname, size(cam_mf, 'calib_im_series', 3), size(region_gray,1));
end
cam_h = size(cam_mf, 'calib_im_series', 1);
cam_w = size(cam_mf, 'calib_im_series', 2);


%%
regions_run = unique(region_gray(:,1));

for n_reg = 1:numel(regions_run)
    Region = regions_run(n_reg);

    idx = find(region_gray(:,1) == Region);
    if ~isequal(idx(:)', idx(1):idx(end))
        error('Region %d frames are not consecutive in %s', Region, im_stack_fname);
    end
    im_ss = cam_mf.calib_im_series(:, :, (idx(1):idx(end)) + frame_offset);

    if ~exist('pt_zero_ord', 'var')
        mean_fr = mean(im_ss,3);
        f1 = figure;
        imagesc(mean_fr');axis image;       % transposed: ginput's [x y] is then [row col] of the frame
        title('Select the zero point');
        pt_zero_ord = ginput(1);
        f1.Children.CLim = f1.Children.CLim/20;
        title('Select the first order point');
        pt_first_ord = ginput(1);
        close(f1);
        for pt = {pt_zero_ord, pt_first_ord}
            p = round(pt{1});
            if p(1) - spot_margin < 1 || p(1) + spot_margin > cam_h || p(2) - spot_margin < 1 || p(2) + spot_margin > cam_w
                error('Spot at [%d %d] is closer than %d px to the frame edge (%dx%d)', p(1), p(2), spot_margin, cam_h, cam_w);
            end
        end
    end

    if plot_stuff
        figure; imagesc(mean(im_ss,3));
        title(['region ' num2str(Region)]);

        figure;
        plot_int = floor(size(im_ss,3)/6);
        for n_plot = 1:6
            interval = (plot_int*(n_plot-1)+1):(plot_int*n_plot);
            subplot(2,3,n_plot);
            imagesc(mean(im_ss(:,:,interval),3));axis image;
            title(sprintf('Gray pix %d-%d', interval(1), interval(end)));
        end
    end

    %%
    f_trace0 = f_lut_get_mean_intensity(im_ss, pt_zero_ord, z_thresh, 1, 'conv_max'); % 'max_fwhm', 'gauss_fit'
    f_trace1 = f_lut_get_mean_intensity(im_ss, pt_first_ord, z_thresh, 1, 'conv_max'); % 'conv', 'max_fwhm', 'gauss_fit'
    gray_ind = (1:size(im_ss,3))'-1;

    %%
    fold_dir = [save_path '\' save_fname '\zero_ord\'];
    if ~exist(fold_dir, 'dir'); mkdir(fold_dir); end
    csvwrite([fold_dir  'raw' num2str(Region) '.csv'], [gray_ind f_trace0]);

    fold_dir = [save_path '\' save_fname '\first_ord\'];
    if ~exist(fold_dir, 'dir'); mkdir(fold_dir); end
    csvwrite([fold_dir  'raw' num2str(Region) '.csv'], [gray_ind f_trace1]);
end
