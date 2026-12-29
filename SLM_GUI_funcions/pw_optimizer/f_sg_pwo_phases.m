function res = f_sg_pwo_phases(app, in)
% Phases + weights (GSW -> fmincon on each spot's W and theta; f_sg_pwo_pattern) on f_sg_pwo_inputs' rows;
% f_sg_pwo_write writes the result. Targets I_targ1P ÷ the 1P PW map (its model is 1P); dump rows held (within) or
% replaced (across); EI Method (f_sg_spot_measure: Disk / Centre field) for the optimization, I_est and the
% reports. Needs the Optimization Toolbox (fmincon). res: w, theta, pt (1P), dumps, level, reports, units_2p (0).
if ~license('test', 'Optimization_Toolbox') || ~exist('fmincon', 'file')
    error('Phases + weights needs the Optimization Toolbox (fmincon): install it, or use Basic');
end
reg1 = in.reg1;
coord_slm = f_sg_xyz_coord_to_slm(reg1, struct('xyzp', in.xyzp), false);   % as uploads, no AO (as the optimizers)
target = in.I1 ./ f_sg_pw_factor(reg1, in.xyzp, in.dump, false);
target(in.dump) = 1;                                         % held / dropped: not a target
W0 = in.W0;
W0(W0 <= 0 | ~isfinite(W0)) = 1;
bd = f_sg_xyz_coord_to_slm(reg1, struct('xyzp', [reg1.beam_dump_xy 0]), false);
source = f_sg_get_beam_amp(reg1, app.UsegaussianbeamampCheckBox.Value);
ps = f_sg_um_to_slm_units(reg1, app.pointsizeumEditField.Value);
measure = f_sg_spot_measure(app);
if strcmp(measure, 'incoherent')                             % it optimizes the interference the formula can't see
    measure = 'field';
    fprintf('Phases + weights: spots measured by Centre field (EI Method Incoherent can''t see interference)\n');
end
fprintf('Phases + weights (%s): %d group(s), %d spot(s), EI Method %s\n', in.mode, ...
        numel(unique(in.groups(~in.dump))), sum(~in.dump), measure);
wb = f_waitbar_initialize(app, sprintf('Phases + weights (%s)...', in.mode));
res = f_sg_pwo_pattern(reg1, coord_slm.xyzp, target, W0, in.groups, in.dump, source, ps, ...
                       reg1.zero_outside_phase_diameter, in.mode, bd.xyzp, struct('measure', measure));
f_waitbar_close(wb);
res.units_2p = false;
if ~isempty(res.level)
    fprintf('  level %.4g per unit I_targ1P (the most demanding spot); %d dump row(s)\n', res.level, numel(res.dumps));
end
for k = 1:numel(res.reports)
    r = res.reports(k);
    fprintf('  group %d: error %.3g, uniformity %.3f, efficiency %.0f%%, zero order %.2f\n', r.group, r.error, ...
            r.uniformity, 100*r.efficiency, r.zero_order);
end
end
