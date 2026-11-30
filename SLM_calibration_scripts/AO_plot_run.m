%% Plot the per-mode scans of a saved AO optimization run (open this file, set the run, press Run)
% Re-draws the live per-mode fit figures from ao_data.mode_data_all in a run file
% (zernike_scan_data_*.mat in SLM_outputs\AO_outputs):
%   - gradient methods (Sequential, Sequential gradient, Full gradient; runs from 11-06 on):
%     intensity vs weight per mode, the spline fit, the regularized fit and the chosen step, as live
%   - Grid search: bead peak intensity vs weight per mode
% One figure per iteration with a subplot per mode, plus a summary of all iterations.

%% settings
fname = '';             % full path of the run .mat; '' = pick a file
iterations = 'all';     % 'all' or e.g. 3:5
modes = 'all';          % 'all' or e.g. [4 6 7]

%% load
if isempty(fname)
    [f, p] = uigetfile('*.mat', 'AO run file (zernike_scan_data_*.mat)');
    if isequal(f, 0); return; end
    fname = fullfile(p, f);
end
s = load(fname, 'ao_data');
if ~isfield(s, 'ao_data') || ~isfield(s.ao_data, 'mode_data_all')
    error('%s has no ao_data.mode_data_all (not an AO optimization run file)', fname);
end
md_all = s.ao_data.mode_data_all;
[~, run_name] = fileparts(fname);

its = find(cellfun(@(c) ~isempty(c), md_all))';
if isempty(its)
    error('%s: no per-mode data saved (gradient runs before 11-06 did not save it)', run_name);
end
if ~ischar(iterations); its = intersect(its, iterations); end

%% per-iteration figures
sum_mode = []; sum_it = []; sum_dw = []; sum_di = [];
for it = its
    md = md_all{it};
    if isfield(md, 'mode_weight_int')       % gradient methods
        mwi = md.mode_weight_int;
        mode_list = unique(mwi(:,1))';
        if ~ischar(modes); mode_list = intersect(mode_list, modes); end
        f1 = figure('Name', sprintf('%s it %d', run_name, it)); f_tile(f1, numel(mode_list));
        x_fit = min(mwi(:,2)):(md.W_step/100):max(mwi(:,2));
        for k = 1:numel(mode_list)
            m = mode_list(k);
            sel = mwi(:,1) == m;
            x0 = mwi(sel,2); y0 = mwi(sel,3);
            subplot(f1.UserData(1), f1.UserData(2), k); hold on;
            plot(x0, y0, 'o');
            if numel(unique(x0)) > 1
                s = 1;                                  % runs before 11-27 were fitted on the weight itself
                if isfield(md, 'fit_x_scale'); s = md.fit_x_scale; end
                yf = fit(x0*s, y0, md.fit_type, 'SmoothingParam', md.weight_spline_smooth);
                yf_fit = yf(x_fit*s);
                yf_reg = yf_fit.*(abs(x_fit)*-md.reg_factor/md.W_step + 1)';
                plot(x_fit, yf_fit, '-'); plot(x_fit, yf_reg, '--');
                plot(md.d_w(m), yf(md.d_w(m)*s)*(abs(md.d_w(m))*-md.reg_factor/md.W_step + 1), 'ro');
            end
            title(sprintf('mode %d; wstep=%.2f; di=%.2f', m, md.d_w(m), md.d_i(m)));
            sum_mode(end+1) = m; sum_it(end+1) = it; sum_dw(end+1) = md.d_w(m); sum_di(end+1) = md.d_i(m); %#ok<SAGROW>
        end
        sgtitle(sprintf('%s, iteration %d', run_name, it), 'interpreter', 'none');
    elseif isfield(md, 'mode') && isfield(md, 'weight')     % Grid search: one entry per scan
        mode_list = unique([md.mode]);
        if ~ischar(modes); mode_list = intersect(mode_list, modes); end
        f1 = figure('Name', sprintf('%s it %d', run_name, it)); f_tile(f1, numel(mode_list));
        for k = 1:numel(mode_list)
            m = mode_list(k);
            d = md([md.mode] == m);
            w = [d.weight]; pk = ([d.X_peak] + [d.Y_peak])/2;
            [wu, ~, g] = unique(w);
            pk_mean = accumarray(g(:), pk(:), [], @mean);
            subplot(f1.UserData(1), f1.UserData(2), k); hold on;
            plot(w, pk, 'o'); plot(wu, pk_mean, '-');
            [~, b] = max(pk_mean); plot(wu(b), pk_mean(b), 'ro');
            title(sprintf('mode %d; best w=%.2f', m, wu(b)));
            base = pk_mean(wu == 0); if isempty(base); base = min(pk_mean); end     % gain vs weight 0
            sum_mode(end+1) = m; sum_it(end+1) = it; sum_dw(end+1) = wu(b); sum_di(end+1) = pk_mean(b) - base(1); %#ok<SAGROW>
        end
        sgtitle(sprintf('%s, iteration %d (grid search)', run_name, it), 'interpreter', 'none');
    else
        fprintf('iteration %d: unknown mode data format, skipped\n', it);
    end
end

%% summary: chosen step and intensity gain per mode, across iterations
if ~isempty(sum_mode)
    ml = unique(sum_mode); il = unique(sum_it);
    DW = nan(numel(il), numel(ml)); DI = DW;
    for k = 1:numel(sum_mode)
        DW(il == sum_it(k), ml == sum_mode(k)) = sum_dw(k);
        DI(il == sum_it(k), ml == sum_mode(k)) = sum_di(k);
    end
    figure('Name', [run_name ' summary']);
    subplot(2,1,1); imagesc(DW, 'AlphaData', ~isnan(DW)); colorbar; title('chosen weight step'); ylabel('iteration'); xlabel('mode');
    set(gca, 'XTick', 1:numel(ml), 'XTickLabel', ml, 'YTick', 1:numel(il), 'YTickLabel', il);
    subplot(2,1,2); imagesc(DI, 'AlphaData', ~isnan(DI)); colorbar; title('intensity gain'); ylabel('iteration'); xlabel('mode');
    set(gca, 'XTick', 1:numel(ml), 'XTickLabel', ml, 'YTick', 1:numel(il), 'YTickLabel', il);
    sgtitle(run_name, 'interpreter', 'none');
end

function f_tile(f, n)
% subplot grid for n modes, stored in the figure (rows, cols)
c = ceil(sqrt(n)); r = ceil(n/c);
f.UserData = [r c];
end
