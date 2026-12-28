function rep = f_sg_pwo_report(m, c, target, free)
% A group's result, as Python's pw_optimizer report: error (MATLAB f_sg_optimize_phase_w's: mean |I_t - pt| / mean
% I_t, I_t = the target scaled to sum(pt)), uniformity (1 - (max - min)/(max + min) of pt ./ target, 1 = every spot
% exactly its share), efficiency (light in the free spots / all), zero order (/ the mean spot), the spot energies.
ev = f_sg_pwo_evaluate(m, c);
pt = ev.pt(logical(free(:)));
target = target(:);
It = target / sum(target) * sum(pt);
rep.error = mean(abs(It - pt)) / mean(It);
r = pt(target > 0) ./ target(target > 0);
rep.uniformity = 1 - (max(r) - min(r)) / (max(r) + min(r));
rep.efficiency = sum(pt) / ev.total;
rep.zero_order = ev.zero_order / mean(pt);
rep.pt = pt;
rep.phase = ev.phase;
end
