function [w, th, rep] = f_sg_pwo_within(m, target, free, w0, th0, opts)
% Phases + weights within one pattern group: GSW on the spot fields, then quasi-Newton on W and theta together
% (port of Python's recipe 'phases_gsw' for one group; fmincon SQP, f_sg_pwo_quasi_newton). opts: gsw_iter (30), qn_iter (200), starts (1), seed (0),
% efficiency_weight (0). With several random starts (seeds seed, seed+1, ...) the best match is kept, then the most
% light in the spots. rep: f_sg_pwo_report of the result.
d = struct('gsw_iter', 30, 'qn_iter', 200, 'starts', 1, 'seed', 0, 'efficiency_weight', 0);
if nargin < 6
    opts = struct();
end
f = fieldnames(d);
for k = 1:numel(f)
    if ~isfield(opts, f{k})
        opts.(f{k}) = d.(f{k});
    end
end
free = logical(free(:));
target = target(:);
best = [];
for k_start = 0:opts.starts - 1
    [wk, thk] = f_sg_pwo_gsw(m, target, free, w0, th0, opts.gsw_iter, opts.seed + k_start);
    [wk, thk] = f_sg_pwo_quasi_newton(m, target, free, wk, thk, 'w+theta', opts.qn_iter, opts.efficiency_weight);
    ev = f_sg_pwo_evaluate(m, wk .* exp(1i*thk));
    loss = f_sg_pwo_loss_within(ev.pt(free), target, ev.total, 0);
    eff = sum(ev.pt(free)) / ev.total;
    if isempty(best) || loss < best.loss - 1e-9 || (abs(loss - best.loss) <= 1e-9 && eff > best.eff)
        best = struct('loss', loss, 'eff', eff, 'w', wk, 'th', thk);
    end
end
w = best.w;
th = best.th;
rep = f_sg_pwo_report(m, w .* exp(1i*th), target, free);
end
