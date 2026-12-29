function res = f_sg_pw_basic(app, in)
% Basic, MATLAB's original W-only optimizer (its loops f_sg_optimize_phase_w / _bd, unchanged), on f_sg_pwo_inputs'
% rows; f_sg_pwo_write writes the result (MATLAB_XYZ_SYNC_PLAN.md R3).
% Its loops simulate in I_est's units (1P, or 2P with I_est = I^2), so its targets are I_targ1P in those units ÷ the
% PW map in the same (B4). Within: each group on its own, its dump rows held (12-29; they were driven to 0, M8).
% Across: within first without the old dump rows (they are replaced); the level = the most demanding spot's real
% light (x PW) per unit target; each group then aims at level x target ÷ PW with a dump spot (f_sg_optimize_phase_w_bd).
% One hologram builder for both (f_sg_xyz_gen_SLM_phase, as uploads; was f_sg_xyz_gen_holo for across, M9: the same
% holograms). res: w, theta, pt (each row's simulated light in res.units_2p's units), dumps, units_2p.
est_2p = logical(app.I_estI22PCheckBox.Value);
if strcmp(f_sg_spot_measure(app), 'incoherent')             % its loop simulates: Disk, its only measure
    fprintf('Basic: spots measured by Disk (its only measure; EI Method Incoherent can''t see interference)\n');
end
reg1 = in.reg1;
n = numel(in.rows);
across = strcmp(in.mode, 'across');
res.units_2p = est_2p;
res.w = in.W0;
res.theta = in.theta0;
res.pt = nan(n, 1);
res.dumps = struct('group', {}, 'W', {}, 'theta', {}, 'energy', {});
f = f_sg_pw_factor(reg1, in.xyzp, in.dump, est_2p);
I_t = in.I1 .^ (1 + est_2p);                                 % the targets in the loops' units
use = true(n, 1);
if across
    use = ~in.dump;                                          % the old dump rows: dropped, replaced
end
ids = unique(in.groups(use & ~in.dump));
plot_w = app.PlotwoptimizationCheckBox.Value;

wb = f_waitbar_initialize(app, sprintf('Basic (%s)...', in.mode));
for k = 1:numel(ids)
    r = find(in.groups == ids(k) & use);
    fix = in.dump(r);
    [holo, cc] = basic_holos(app, reg1, in.xyzp(r, :), res.w(r));
    w_out = f_sg_optimize_phase_w(app, reg1, holo, cc, I_t(r(~fix)) ./ f(r(~fix)), plot_w, fix);
    res.w(r) = w_out.w_final;
    res.pt(r) = w_out.I_final;
    res.theta(r(~fix)) = 0;                                  % W only: an older theta would not fit
    f_waitbar_update(wb, k / numel(ids) / (1 + across), sprintf('Basic (%s)...', in.mode));
end
if across
    tg = find(use);
    level = min(res.pt(tg) .* f(tg) ./ I_t(tg));             % real light per unit target, the most demanding spot
    coord_bd.xyzp = [reg1.beam_dump_xy 0];
    coord_bd.W_est = 0;
    [holo_bd, cc_bd] = f_sg_xyz_gen_holo(coord_bd, reg1);
    if reg1.zero_outside_phase_diameter
        holo_bd(~reg1.holo_mask) = 0;
    end
    for k = 1:numel(ids)
        r = find(in.groups == ids(k) & use);
        [holo, cc] = basic_holos(app, reg1, in.xyzp(r, :), res.w(r));
        w_out = f_sg_optimize_phase_w_bd(app, holo, holo_bd, cc, cc_bd, level * I_t(r) ./ f(r), plot_w);
        res.w(r) = w_out.w_final;
        res.pt(r) = w_out.I_final;
        res.theta(r) = 0;
        res.dumps(end + 1) = struct('group', ids(k), 'W', w_out.wbd_final, 'theta', 0, 'energy', w_out.Ibd_final);
        f_waitbar_update(wb, 0.5 + k / numel(ids) / 2, 'Basic (across)...');
    end
end
f_waitbar_close(wb);
end

function [holo, coord_corr] = basic_holos(app, reg1, xyzp, w)
% Each target's hologram as uploads build it (no AO, the pupil rule for depth targets; Zero outside: 0 outside).
coord.idx = (1:size(xyzp, 1))';
coord.xyzp = xyzp;
coord.W_est = w;
coord.I_targ = ones(size(w));
coord.I_targ1P = coord.I_targ;
coord_corr = f_sg_coord_correct(reg1, coord);
[~, holo] = f_sg_xyz_gen_SLM_phase(app, coord, reg1, 0, 'Superposition');
if reg1.zero_outside_phase_diameter
    for n_ph = 1:size(holo, 3)
        h = holo(:, :, n_ph);
        h(~reg1.holo_mask) = 0;
        holo(:, :, n_ph) = h;
    end
end
end
