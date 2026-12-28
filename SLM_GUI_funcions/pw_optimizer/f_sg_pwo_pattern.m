function res = f_sg_pwo_pattern(reg1, xyzp, I_targ1P, W0, groups, dump, source, point_size, zero_outside, mode, bd_slm, opts)
% Phases + weights on a table's rows (port of Python pw_optimizer/recipes.run_pattern, recipe 'phases_gsw').
%   within: each Pattern group on its own (f_sg_pwo_within: GSW -> quasi-Newton), its dump rows held.
%   across: within first (the old dump rows dropped: they are replaced); the level = the most demanding spot's energy
%   per unit I_targ1P; each group above it gets a dump spot at bd_slm (the region's beam dump, SLM units, z = 0) and
%   its spots go to level x I_targ1P (absolute energy) with the dump's weight and phase as two more variables, the dump
%   not scored (MATLAB's across idea, f_sg_optimize_phase_w_bd, with the new solver).
% xyzp: SLM units (after the XYZ calibration); I_targ1P > 0 for every optimized row; dump: the existing dump rows.
% opts: f_sg_pwo_within's (gsw_iter, qn_iter, starts, seed, efficiency_weight) + across_iter (300) + measure
% ('disk' / 'field', f_sg_pwo_model: the optimization, pt, the level and the reports all on it).
% res: w, theta, pt (each row's energy in the final hologram; dropped dump rows: NaN), level, dumps (group, W, theta,
% energy, share of the light), reports (group, f_sg_pwo_report fields; across: with the group's new dump).
if nargin < 12
    opts = struct();
end
if ~isfield(opts, 'across_iter')
    opts.across_iter = 300;
end
if ~isfield(opts, 'measure')
    opts.measure = 'disk';
end
if ~any(strcmp(mode, {'within', 'across'}))
    error('f_sg_pwo_pattern: mode ''%s'': within or across', mode);
end
I_targ1P = I_targ1P(:); groups = groups(:); dump = logical(dump(:));
ids = unique(groups);
ids = ids(arrayfun(@(g) any(~dump(groups == g)), ids));
bad = find(~dump & ismember(groups, ids) & ~(I_targ1P > 0));
if ~isempty(bad)
    error('Phases + weights: I_targ must be > 0 (row(s) %s): remove them, make them beam-dump rows, or use Classic', ...
          num2str(bad(:)'));
end
w = W0(:);
th = zeros(numel(w), 1);
after = cell(numel(ids), 1);
for k = 1:numel(ids)
    rows = find(groups == ids(k));
    if strcmp(mode, 'across')
        rows = rows(~dump(rows));
    end
    free = ~dump(rows);
    m = f_sg_pwo_model(reg1, xyzp(rows, :), source, point_size, zero_outside, opts.measure);
    [wg, thg] = f_sg_pwo_within(m, I_targ1P(rows(free)), free, w(rows), th(rows), opts);
    w(rows) = wg; th(rows) = thg;
    ev = f_sg_pwo_evaluate(m, wg .* exp(1i*thg));
    after{k} = struct('rows', rows(free), 'pt', ev.pt(free));
end
res.level = [];
res.dumps = struct('group', {}, 'W', {}, 'theta', {}, 'energy', {}, 'share', {});
if strcmp(mode, 'across')
    res.level = min(cellfun(@(a) min(a.pt ./ I_targ1P(a.rows)), after));
    for k = 1:numel(ids)
        rows = after{k}.rows;
        ratio = sum(after{k}.pt) / sum(I_targ1P(rows));
        if ratio <= res.level * (1 + 1e-3)
            continue                                         % the most demanding group needs no dump
        end
        n = numel(rows);
        m = f_sg_pwo_model(reg1, [xyzp(rows, :); bd_slm(:)'], source, point_size, zero_outside, opts.measure);
        w0 = [w(rows); sqrt(sum(w(rows).^2) * (ratio / res.level - 1))];   % a 2-component guess for the dump
        th0 = [th(rows); 0];
        scored = [true(n, 1); false];
        [wq, tq] = f_sg_pwo_quasi_newton(m, res.level * I_targ1P(rows), true(n + 1, 1), w0, th0, 'w+theta', ...
                                         opts.across_iter, 0, 1e-3, 'absolute', scored);
        w(rows) = wq(1:n); th(rows) = tq(1:n);
        ev = f_sg_pwo_evaluate(m, wq .* exp(1i*tq));
        res.dumps(end + 1) = struct('group', ids(k), 'W', wq(n + 1), 'theta', tq(n + 1), 'energy', ev.pt(n + 1), ...
                                    'share', ev.pt(n + 1) / ev.total);
    end
end
res.w = w;
res.theta = th;
res.pt = nan(numel(w), 1);
res.reports = struct('group', {}, 'error', {}, 'uniformity', {}, 'efficiency', {}, 'zero_order', {}, 'pt', {});
for k = 1:numel(ids)
    rows = find(groups == ids(k));
    if strcmp(mode, 'across')
        rows = rows(~dump(rows));                            % the old dump rows are replaced: the hologram uploaded
    end
    xyz_g = xyzp(rows, :);
    c = w(rows) .* exp(1i*th(rows));
    free = ~dump(rows);
    d = find([res.dumps.group] == ids(k), 1);
    if ~isempty(d)                                           % across: the group's new dump spot
        xyz_g = [xyz_g; bd_slm(:)'];
        c = [c; res.dumps(d).W * exp(1i*res.dumps(d).theta)];
        free = [free; false];
    end
    m = f_sg_pwo_model(reg1, xyz_g, source, point_size, zero_outside, opts.measure);
    ev = f_sg_pwo_evaluate(m, c);
    res.pt(rows) = ev.pt(1:numel(rows));
    rep = f_sg_pwo_report(m, c, I_targ1P(rows(~dump(rows))), free);
    res.reports(end + 1) = struct('group', ids(k), 'error', rep.error, 'uniformity', rep.uniformity, ...
                                  'efficiency', rep.efficiency, 'zero_order', rep.zero_order, 'pt', rep.pt);
end
end
