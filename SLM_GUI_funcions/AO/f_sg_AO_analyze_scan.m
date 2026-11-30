function [AO_correction_new, ao_temp, intensity_change] = f_sg_AO_analyze_scan(frames2, grad_scan_seq, ao_params, ao_temp)

reg_factor = ao_params.reg_factor;

n_it = ao_temp.n_it;
num_scans = numel(grad_scan_seq);

% can optimize most problematic mode here
intensity = zeros(num_scans, 1);
for n_scan = 1:num_scans
    deets1 = f_get_PFS_deets_fast(frames2(:,:,n_scan), [ao_params.sigma_pixels, ao_params.sigma_pixels], [], ao_params.centre_prior_sigma, ao_params.reg_subtract_bg);
    if ao_params.intensity_use_peak
        intensity(n_scan) = deets1.intensity_peak;
    else
        intensity(n_scan) = deets1.intensity_mean_sm;
    end
end

% regulariser on the signal above background (AO_params.reg_subtract_bg): the penalty below then
% doesn't grow with background/offset. Background = median of the bead windows (bead is a small part)
reg_bg = [];
if ao_params.reg_subtract_bg
    reg_bg = median(double(frames2(:)));
end

mode_weight_int = [cat(1, grad_scan_seq{:}), intensity];
modes2 = unique(mode_weight_int(:,1));
num_modes_all = size(ao_temp.zernike_nm_all ,1);
x_modes_all = 1:num_modes_all;

init_coor_all = zeros(1,num_modes_all);
for n_corr = 1:size(ao_temp.init_AO_correction,1)
    init_coor_all(ao_temp.init_AO_correction(n_corr,1)) = init_coor_all(ao_temp.init_AO_correction(n_corr,1)) + ao_temp.init_AO_correction(n_corr,2);
end

if 1
    d_w = zeros(num_modes_all,1);
    d_i = zeros(num_modes_all,1);
    
    x_fit = min(mode_weight_int(:,2)):(ao_temp.W_step/100):max(mode_weight_int(:,2));
    % the spline's smoothing (SmoothingParam) is not scale-free: as the step halves the weights get closer
    % and the same param smooths 8x more per halving (straight line -> peak at the range edge). Fit on
    % w x (first W step / this W step) so every pass smooths as the first one (11-27)
    fit_x_scale = ao_params.W_step / ao_temp.W_step;

    for n_mode = 1:numel(modes2)
        idx1 = mode_weight_int(:,1) == modes2(n_mode);

        x0 = mode_weight_int(idx1,2);
        y0 = mode_weight_int(idx1,3);

        if 1
            yf = fit(x0*fit_x_scale, y0, 'smoothingspline','SmoothingParam', ao_params.weight_spline_smooth);
        else
            yf = fit(x0 ,y0, 'gauss1');
        end
%         yf_spl1 = fit(x0 ,y0, 'smoothingspline','SmoothingParam', 0.5);
%         yf_poly = fit(x0 ,y0, 'poly2');
%         
%         err_yf = mean(abs(yf(x0) - y0));
%         err_spl = mean(abs(yf_spl1(x0) - y0));
%         err_poly = mean(abs(yf_poly(x0) - y0));
%         
%         err_total = mean(abs(y0 - mean(y0)));
%         
%         1 - err_spl/err_total;
%         
%         1 - err_poly/err_total;
%         
        yf_fit = yf(x_fit*fit_x_scale);
        [idx2, yf_reg] = f_sg_weighted_peak(yf_fit, (abs(x_fit)* -reg_factor/ao_temp.W_step + 1)', ...
            ao_params.reg_subtract_bg, reg_bg);
        peak_loc = x_fit(idx2);

        figure; hold on;
        plot(x0, y0, 'o')
        plot(x_fit, yf_fit, '-')
        plot(x_fit, yf_reg, '--')
        plot(peak_loc, yf_reg(idx2), 'ro')
        title(sprintf('iter %d; mode %d; wstep=%.2f; di=%.2f', n_it, modes2(n_mode), peak_loc, yf(peak_loc*fit_x_scale) - yf(0)))

        d_w(modes2(n_mode)) = peak_loc;
        d_i(modes2(n_mode)) = yf(peak_loc*fit_x_scale) - yf(0);
    end
    
    if sum(d_i)
        w_step = d_w .* d_i/sum(d_i);
        intensity_change = sum(d_i .* d_i/sum(d_i));
    else
        w_step = d_w;
        intensity_change = sum(d_i);
    end

else
    [~, sort_idx] = sort(mode_weight_int(:,2));
    mode_weight_int2 = mode_weight_int(sort_idx,:);

    [~, sort_idx2] = sort(mode_weight_int2(:,1));
    mode_weight_int3 = mode_weight_int2(sort_idx2,:);

    mode_weight_int4 = squeeze(mean(reshape(mode_weight_int3, ao_params.scans_per_mode, [], 3),1));
    mode_weight_int5 = reshape(mode_weight_int4, num_weights, [], 3);

    intens2 = mode_weight_int5(:,:,3);

    d_w = ao_params.W_step;
    d_i = ((intens2(end,:) - intens2(1,:))/mean(intens2(:)))';

    grad2 = d_i/d_w;

    w_step2 = grad2*d_w*step_size;
    w_step(modes2) = w_step2;
end

% the per-mode scan behind the live figures, saved with the run (ao_data.mode_data_all) to re-plot later:
% mode_weight_int = [mode, weight, intensity] per scan; refit each mode with the spline below (on weight x fit_x_scale) to redraw it
ao_temp.mode_data_all{n_it} = struct('mode_weight_int', mode_weight_int, 'd_w', d_w, 'd_i', d_i, ...
    'fit_type', 'smoothingspline', 'weight_spline_smooth', ao_params.weight_spline_smooth, ...
    'reg_factor', reg_factor, 'W_step', ao_temp.W_step, 'reg_bg', reg_bg, 'fit_x_scale', fit_x_scale);

ao_temp.step_size_all(n_it) = sum(abs(w_step));
ao_temp.w_step_all(n_it, :) = w_step;

ao_temp.step_size_all(~ao_temp.good_correction) = 0;
ao_temp.w_step_all(~ao_temp.good_correction, :) = 0;

w_step_all_cum = cumsum(ao_temp.w_step_all,1)+init_coor_all;
corr_all_weights_ma = zeros(n_it, num_modes_all);
for n_it2 = 1:n_it
    it_start = max(n_it2 - ao_params.ma_num_it , 1);
    corr_all_weights_ma(n_it2,:) = mean(ao_temp.w_step_all(it_start:n_it2,:),1);
end

AO_correction_new = [modes2, w_step(modes2)];

x_it = 1:n_it;
    
% progress figure f2 exists only with Plot progress on (f_sg_AO_init_xy_align), and may have been closed
if isfield(ao_temp, 'f2') && isgraphics(ao_temp.f2)
    figure(ao_temp.f2)
    subplot(ao_temp.sp2{1})
    plot([0 x_it(ao_temp.z_all_idx)], [ao_params.init_coord.xyzp(3); ao_temp.z_all(ao_temp.z_all_idx)], 'k-o');
    xlabel('iteration');
    ylabel('z location (um)');

    subplot(ao_temp.sp2{2}); hold off;
    plot([0 x_it], [0; ao_temp.step_size_all(x_it)], 'k-o'); hold on;
    plot(x_it, ao_temp.d_w_all(x_it));
    xlabel('iteration');
    ylabel('w mag');
    legend('total step size', 'd_w', 'location', 'northwest');

    color1 = gray(n_it+2);
    subplot(ao_temp.sp2{3}); hold off;
    plot(x_modes_all, zeros(num_modes_all, 1), '-o', 'color', color1(n_it+1,:)); hold on;
    for n_it2 = 1:n_it
        plot(x_modes_all, w_step_all_cum(n_it2,:), '-o', 'color', color1(n_it+1-n_it2,:));
    end
    plot(x_modes_all, w_step_all_cum(n_it2,:), 'r-o');
    xlabel('all modes');
    ylabel('cumul corr weight');

    subplot(ao_temp.sp2{4});
    plot(x_modes_all, zeros(num_modes_all, 1), '-o', 'color', color1(n_it+1,:)); hold on;
    for n_it2 = 1:n_it
        plot(x_modes_all, ao_temp.w_step_all(n_it2,:), '-o', 'color', color1(n_it+1-n_it2,:));
    end
    plot(x_modes_all, ao_temp.w_step_all(n_it2,:), 'r-o');
    xlabel('all modes');
    ylabel('corr step size');


    subplot(ao_temp.sp2{5})
    plot(x_modes_all, zeros(num_modes_all, 1), '-o', 'color', color1(n_it+1,:)); hold on;
    for n_it2 = 1:n_it
        plot(x_modes_all, corr_all_weights_ma(n_it2,:), '-o', 'color', color1(n_it+1-n_it2,:));
    end
    plot(x_modes_all, corr_all_weights_ma(n_it2,:), 'r-o');
    xlabel('all modes');
    ylabel('ma step size');

end
end