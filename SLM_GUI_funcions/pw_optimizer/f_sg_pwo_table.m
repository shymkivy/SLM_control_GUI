function f_sg_pwo_table(app, mode, all_pat)
% The point-weight optimizers on the XYZ table, one path for all (MATLAB_XYZ_SYNC_PLAN.md R3, 12-29; Optimize,
% f_sg_pwo_optimize, calls it with the Scope; f_sg_pw_correct_weights_within_pat / _across_pat are thin wrappers):
%   f_sg_pwo_inputs (rows, dumps, I_targ1P) -> the chosen optimizer (OptimizerDropDown, f_sg_pwo_selected):
%   Basic (f_sg_pw_basic: MATLAB's loops, unchanged) or Phases + weights (f_sg_pwo_phases) -> f_sg_pwo_write
%   (W_est >= 0 with theta, I_est = the real spots, dump rows).
% within: the groups `all_pat` (default: the selected rows' groups, else all), dump rows held. across: every group,
% the old dump rows replaced by one per group above the level.
if ~exist('all_pat', 'var')
    all_pat = [];
end
if isempty(app.UIImagePhaseTable.Data)
    disp('Point-weight optimizer: the XYZ table is empty');
    return
end
opt = f_sg_pwo_selected(app);                           % incoherent / basic / phases
in = f_sg_pwo_inputs(app, mode, all_pat);
if ~any(~in.dump)
    disp('Point-weight optimizer: no target rows in scope (select a row of the pattern)');
    return
end
if strcmp(mode, 'across')                                   % a target on the dump: its light mixes with the dump spot's
    ps = app.pointsizeumEditField.Value;
    bd = in.reg1.beam_dump_xy;
    near = find(~in.dump & hypot(in.xyzp(:, 1) - bd(1), in.xyzp(:, 2) - bd(2)) <= ps & abs(in.xyzp(:, 3)) <= ps);
    for j = near(:)'
        warning('Across: target Idx %g (pattern %g) at (%g, %g, %g) is within the point size (%g um) of the beam dump (%g, %g): its light and the dump''s overlap', ...
                in.tab.Idx(in.rows(j)), in.groups(j), in.xyzp(j, 1), in.xyzp(j, 2), in.xyzp(j, 3), ps, bd(1), bd(2));
    end
end
switch opt
    case 'incoherent'
        name = 'Incoherent';
        res = f_sg_pwo_incoherent(app, in);
    case 'phases'
        name = 'Phases + weights';
        res = f_sg_pwo_phases(app, in);
    otherwise
        name = 'Basic';
        res = f_sg_pw_basic(app, in);
end
f_sg_pwo_write(app, in, res);
if isfield(res, 'reestimate') && res.reestimate              % a formula has no simulated spots: Estimate's I_est
    f_sg_update_table_intensity(app, unique(in.groups));
end
fprintf('%s (%s): %d group(s) done\n', name, mode, numel(unique(in.groups(~in.dump))));
end
