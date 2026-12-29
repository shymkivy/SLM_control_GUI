function res = f_sg_pwo_incoherent(app, in)
% The Incoherent optimizer (instant, a formula, no interference; port of Python pw_optimizer/recipes._run_incoherent)
% on f_sg_pwo_inputs' rows; f_sg_pwo_write writes it, then Estimate intensity (EI Method) gives its I_est.
% Within: W^2 proportional to I_targ1P / (aperture x PW) in each group (f_sg_incoherent_aperture: spots with depth or
% Zero outside get only the pupil's light), scaled to keep the held dump rows' share. Across: each group's level
% (light per unit I_targ1P) = all x eff / sum W^2; the most demanding sets it; each group above gets a dump with
% W^2 = all x pi/4 / level - sum W^2. Right for random patterns of several spots (~5-10 %); wrong for grids, lines and
% a few unequal spots (interference; a phase-only hologram exaggerates unequal spots): use Phases + weights. theta 0.
reg1 = in.reg1;
src = f_sg_get_beam_amp(reg1, app.UsegaussianbeamampCheckBox.Value);
xs = f_sg_xyz_coord_to_slm(reg1, struct('xyzp', in.xyzp), false);
[ap, total] = f_sg_incoherent_aperture(reg1, xs.xyzp, src, reg1.zero_outside_phase_diameter);
I1 = in.I1 ./ f_sg_pw_factor(reg1, in.xyzp, in.dump, false);   % the simulated spots aim at I_targ1P / PW
bad = find(~in.dump & ~(I1 > 0));
if ~isempty(bad)
    error('Incoherent: I_targ must be > 0 (row(s) %s): remove them or make them beam-dump rows', ...
          num2str(in.rows(bad)'));
end
across = strcmp(in.mode, 'across');
n = numel(in.rows);
res.w = in.W0;
res.theta = in.theta0;
res.pt = nan(n, 1);                                          % I_est: Estimate's, after the write (reestimate)
res.units_2p = false;
res.reestimate = true;
res.level = [];
res.dumps = struct('group', {}, 'W', {}, 'theta', {}, 'energy', {});
ids = unique(in.groups(~in.dump));
for k = 1:numel(ids)
    free = find(in.groups == ids(k) & ~in.dump);
    w2 = I1(free) ./ ap(free);
    old = sum(in.W0(free) .^ 2);
    if ~across && any(in.groups == ids(k) & in.dump) && old > 0
        w2 = w2 * old / sum(w2);                             % the held dump rows keep their share
    end
    res.w(free) = sqrt(w2);
    res.theta(free) = 0;
end
fprintf('Incoherent (%s): %d group(s), %d spot(s): W^2 ~ I_targ1P / (aperture x PW)\n', in.mode, numel(ids), ...
        sum(~in.dump));
if across
    lv = zeros(numel(ids), 1);
    for k = 1:numel(ids)
        free = in.groups == ids(k) & ~in.dump;
        eff = 1;
        if sum(free) > 1
            eff = pi / 4;
        end
        lv(k) = total * eff / sum(res.w(free) .^ 2);
    end
    res.level = min(lv);
    fprintf('  level %.4g per unit I_targ1P (the most demanding pattern)\n', res.level);
    for k = 1:numel(ids)
        if lv(k) <= res.level * (1 + 1e-9)
            continue
        end
        free = in.groups == ids(k) & ~in.dump;
        wd2 = total * pi / 4 / res.level - sum(res.w(free) .^ 2);
        if wd2 > 0
            res.dumps(end + 1) = struct('group', ids(k), 'W', sqrt(wd2), 'theta', 0, 'energy', NaN);
        else
            fprintf('  pattern %g: no dump can bring it to the level (a dump costs its 1 -> pi/4 efficiency)\n', ids(k));
        end
    end
end
end
