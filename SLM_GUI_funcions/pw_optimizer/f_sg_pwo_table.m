function f_sg_pwo_table(app, mode, all_pat)
% Phases + weights on the XYZ table (the counterpart of f_sg_pw_correct_weights_within_pat / _across_pat, which call
% it when the Point weights optimizer dropdown says so). Same inputs as Classic: the current region, Point size and
% Use gaussian beam amp, the region's point-weight map (the target / power_corr, I_est x power_corr), beam-dump rows
% at the region's beam_dump_xy with Z = 0. Targets are I_targ1P (the 2P box applied; Classic uses I_targ, mistake M6).
% within: the groups `all_pat` (default: the selected rows' groups, else all), dump rows held.
% across: every group; the old dump rows replaced by one per group above the level (Idx 999, as Classic).
% Spot measure dropdown (f_sg_spot_measure: Disk / Centre field): the optimization, I_est and the reports use it.
% Writes W_est, theta and I_est; prints a report per group. Needs the Optimization Toolbox (fmincon).
if ~license('test', 'Optimization_Toolbox') || ~exist('fmincon', 'file')
    error('Phases + weights needs the Optimization Toolbox (fmincon): install it, or use Classic (MATLAB)');
end
tab_data = app.UIImagePhaseTable.Data;
if isempty(tab_data)
    disp('Phases + weights: the XYZ table is empty');
    return
end
if ~ismember('theta', tab_data.Properties.VariableNames)
    tab_data.theta = zeros(height(tab_data), 1);
end
reg1 = f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value);
bd_xy = reg1.beam_dump_xy;
is_dump = tab_data.X == bd_xy(1) & tab_data.Y == bd_xy(2) & tab_data.Z == 0;   % Classic's rule
if strcmp(mode, 'within')
    if ~exist('all_pat', 'var') || isempty(all_pat)
        if ~isempty(app.UIImagePhaseTableSelection)
            all_pat = unique(tab_data.Pattern(app.UIImagePhaseTableSelection(:, 1)));
        else
            all_pat = unique(tab_data.Pattern);
        end
    end
    use = ismember(tab_data.Pattern, all_pat);
else
    use = true(height(tab_data), 1);
end
rows = find(use);
coord.xyzp = [tab_data.X(rows), tab_data.Y(rows), tab_data.Z(rows)];
coord.I_targ = tab_data.I_targ(rows);
coord_slm = f_sg_xyz_coord_to_slm(reg1, coord, false);       % as uploads, no AO (MATLAB: optimizers use apply_AO 0)
if app.I_targI22PCheckBox.Value
    I1 = sqrt(tab_data.I_targ(rows));
else
    I1 = tab_data.I_targ(rows);
end
power_corr = f_sg_apply_xy_power_corr(reg1.pw_corr_data, coord.xyzp(:, 1:2));
target = I1 ./ power_corr;
bd = f_sg_xyz_coord_to_slm(reg1, struct('xyzp', [bd_xy 0]), false);
source = f_sg_get_beam_amp(reg1, app.UsegaussianbeamampCheckBox.Value);
ps = f_sg_um_to_slm_units(reg1, app.pointsizeumEditField.Value);
dump = is_dump(rows);
target(dump) = 1;                                            % held / dropped: not a target
W0 = tab_data.W_est(rows);
W0(W0 <= 0 | ~isfinite(W0)) = 1;
measure = f_sg_spot_measure(app);
fprintf('Phases + weights (%s): %d group(s), %d spot(s), spot measure %s\n', mode, ...
        numel(unique(tab_data.Pattern(rows(~dump)))), sum(~dump), measure);
wb = f_waitbar_initialize(app, sprintf('Phases + weights (%s)...', mode));
res = f_sg_pwo_pattern(reg1, coord_slm.xyzp, target, W0, tab_data.Pattern(rows), dump, source, ps, ...
                       reg1.zero_outside_phase_diameter, mode, bd.xyzp, struct('measure', measure));
f_waitbar_close(wb);

keep = rows;
if strcmp(mode, 'across')
    keep = rows(~dump);                                      % the old dump rows: replaced
end
tab_data.W_est(keep) = res.w(ismember(rows, keep));
tab_data.theta(keep) = res.theta(ismember(rows, keep));
tab_data.I_est(keep) = res.pt(ismember(rows, keep)) .* power_corr(ismember(rows, keep));
if strcmp(mode, 'across')
    tab_data(rows(dump), :) = [];
    for d = 1:numel(res.dumps)
        new_row = f_sg_initialize_tabxyz(app, 1);
        new_row.Idx = 999;
        new_row.Pattern = res.dumps(d).group;
        new_row.X = bd_xy(1);
        new_row.Y = bd_xy(2);
        new_row.I_targ = 0;
        new_row.W_est = res.dumps(d).W;
        new_row.theta = res.dumps(d).theta;
        new_row.I_est = res.dumps(d).energy;
        tab_data = [tab_data; new_row(:, tab_data.Properties.VariableNames)]; %#ok<AGROW>
    end
    tab_data = sortrows(tab_data, 'Idx');
end
app.UIImagePhaseTable.Data = tab_data;
if ~isempty(res.level)
    fprintf('  level %.4g per unit I_targ1P (the most demanding spot); %d dump row(s)\n', res.level, numel(res.dumps));
end
for k = 1:numel(res.reports)
    r = res.reports(k);
    fprintf('  group %d: error %.3g, uniformity %.3f, efficiency %.0f%%, zero order %.2f\n', r.group, r.error, ...
            r.uniformity, 100*r.efficiency, r.zero_order);
end
end
